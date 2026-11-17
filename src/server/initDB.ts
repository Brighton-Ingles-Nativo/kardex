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
const sampleProducts = [
  { codigo: 'PROD-001', nombre: 'Laptop Dell XPS 13', unidadMedida: 'UNIDAD', tipoMercaderia: 'MERCADERIA' },
  { codigo: 'PROD-002', nombre: 'Monitor LG 27"', unidadMedida: 'UNIDAD', tipoMercaderia: 'MERCADERIA' },
  { codigo: 'PROD-003', nombre: 'Teclado Mecánico Keychron', unidadMedida: 'UNIDAD', tipoMercaderia: 'MERCADERIA' },
];
const sampleThirdParties = [
  { tipoTercero: 'PROVEEDOR', documentoIdentidad: '20100200300', razonSocial: 'Tech Supplies S.A.' },
  { tipoTercero: 'CLIENTE', documentoIdentidad: '10400500600', razonSocial: 'Juan Pérez' },
];

export async function initDB() {
  await prisma.$transaction(async (tx) => {
    await tx.unidadMedida.createMany({ data: units, skipDuplicates: true });
    await tx.tipoOperacion.createMany({ data: operationTypes, skipDuplicates: true });
    await tx.tipoExistencia.createMany({ data: existenceTypes, skipDuplicates: true });
    await tx.tipoTercero.createMany({ data: [{ nombre: 'CLIENTE' }, { nombre: 'PROVEEDOR' }], skipDuplicates: true });
    await tx.tipoComprobante.createMany({ data: receiptTypes, skipDuplicates: true });

    for (const product of sampleProducts) {
      await tx.producto.upsert({ where: { codigo: product.codigo }, create: product, update: {} });
    }
    for (const thirdParty of sampleThirdParties) {
      await tx.tercero.upsert({
        where: { documentoIdentidad: thirdParty.documentoIdentidad },
        create: thirdParty,
        update: {},
      });
    }

    await tx.tipoComprobante.updateMany({
      where: { nombre: 'OTROS', codigoSunat: null },
      data: { codigoSunat: '00' },
    });
    const missingReceiptCodes = await tx.tipoComprobante.findMany({
      where: { codigoSunat: null },
      orderBy: { id: 'asc' },
      select: { id: true },
    });
    for (const [index, receipt] of missingReceiptCodes.entries()) {
      await tx.tipoComprobante.update({
        where: { id: receipt.id },
        data: { codigoSunat: String(13 + index).padStart(2, '0') },
      });
    }

    const codedReceipts = await tx.tipoComprobante.findMany({
      where: { codigoSunat: { not: null } },
      select: { nombre: true, codigoSunat: true },
    });
    for (const receipt of codedReceipts) {
      if (receipt.codigoSunat === null) continue;
      await tx.movimientoCabecera.updateMany({
        where: { tipoComprobante: receipt.nombre },
        data: { tipoComprobante: receipt.codigoSunat },
      });
    }
  });
}
