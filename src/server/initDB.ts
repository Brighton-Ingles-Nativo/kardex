import { prisma } from './prisma.js';

const units = ['UNIDAD', 'KG', 'LITRO', 'CAJA'].map((nombre) => ({ nombre }));
const operationTypes = [
  { codigoSunat: '02', nombre: 'COMPRA', tipoMovimiento: 'ENTRADA' },
  { codigoSunat: '01', nombre: 'VENTA', tipoMovimiento: 'SALIDA' },
  { codigoSunat: '16', nombre: 'SALDO INICIAL', tipoMovimiento: 'ENTRADA' },
  { codigoSunat: '05', nombre: 'DEVOLUCIÓN RECIBIDA', tipoMovimiento: 'ENTRADA' },
  { codigoSunat: '06', nombre: 'DEVOLUCIÓN ENTREGADA', tipoMovimiento: 'SALIDA' },
  { codigoSunat: '07', nombre: 'ENTRADAS', tipoMovimiento: 'ENTRADA' },
  { codigoSunat: '08', nombre: 'SALIDAS', tipoMovimiento: 'SALIDA' },
  { codigoSunat: '99', nombre: 'AJUSTE / OTROS', tipoMovimiento: 'AJUSTE' },
];
const existenceTypes = [
  { codigoSunat: '01', nombre: 'MERCADERIA' },
  { codigoSunat: '02', nombre: 'PRODUCTO TERMINADO' },
  { codigoSunat: '03', nombre: 'MATERIA PRIMA' },
  { codigoSunat: '04', nombre: 'ENVASES Y EMBALAJES' },
  { codigoSunat: '05', nombre: 'SUMINISTROS DIVERSOS' },
];
const receiptTypes = [
  { codigoSunat: '01', nombre: 'FACTURA' },
  { codigoSunat: '03', nombre: 'BOLETA' },
  { codigoSunat: '09', nombre: 'GUÍA REMISIÓN' },
  { codigoSunat: '12', nombre: 'TICKET' },
  { codigoSunat: '00', nombre: 'OTROS' },
];
export async function initDB() {
  await prisma.$transaction(async (tx) => {
    const company = await tx.empresa.findUnique({ where: { codigo: 'PALMA_DEL_RIO' }, select: { id: true } });
    if (!company) throw new Error('No existe la empresa Palma del Río');

    await tx.unidadMedida.createMany({ data: units.map((unit) => ({ ...unit, empresaId: company.id })), skipDuplicates: true });
    await tx.tipoOperacion.createMany({ data: operationTypes.map((row) => ({ ...row, empresaId: company.id })), skipDuplicates: true });
    await tx.tipoExistencia.createMany({ data: existenceTypes.map((row) => ({ ...row, empresaId: company.id })), skipDuplicates: true });
    await tx.tipoTercero.createMany({
      data: [{ nombre: 'CLIENTE' }, { nombre: 'PROVEEDOR' }].map((row) => ({ ...row, empresaId: company.id })),
      skipDuplicates: true,
    });
    await tx.tipoComprobante.createMany({ data: receiptTypes.map((row) => ({ ...row, empresaId: company.id })), skipDuplicates: true });

    await tx.tipoComprobante.updateMany({
      where: { empresaId: company.id, nombre: 'OTROS', codigoSunat: null },
      data: { codigoSunat: '00' },
    });
    const missingReceiptCodes = await tx.tipoComprobante.findMany({
      where: { empresaId: company.id, codigoSunat: null },
      orderBy: { id: 'asc' },
      select: { id: true },
    });
    for (const [index, receipt] of missingReceiptCodes.entries()) {
      await tx.tipoComprobante.update({
        where: { empresaId_id: { empresaId: company.id, id: receipt.id } },
        data: { codigoSunat: String(13 + index).padStart(2, '0') },
      });
    }

    const codedReceipts = await tx.tipoComprobante.findMany({
      where: { empresaId: company.id, codigoSunat: { not: null } },
      select: { nombre: true, codigoSunat: true },
    });
    for (const receipt of codedReceipts) {
      if (receipt.codigoSunat === null) continue;
      await tx.movimientoCabecera.updateMany({
        where: { empresaId: company.id, tipoComprobante: receipt.nombre },
        data: { tipoComprobante: receipt.codigoSunat },
      });
    }
  });
}
