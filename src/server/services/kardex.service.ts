import type { Prisma } from '../../generated/prisma/client';
import { prisma } from '../prisma.js';

type TransactionClient = Prisma.TransactionClient;
type MovementHeader = {
  id: number;
  empresaId: number;
  tipoOperacion: string;
  estado: string | null;
  moneda: string | null;
  tipoCambio: number | null;
};
type MovementDetail = {
  id: number;
  productoId: number | null;
  cantidad: number;
  costoUnitario: number;
  costoTotal: number;
};

export async function applyKardex(
  tx: TransactionClient,
  detail: MovementDetail,
  header: MovementHeader,
  isReversal = false,
) {
  if (detail.productoId === null) throw new Error('El detalle no tiene producto asociado');
  const product = await tx.producto.findUnique({
    where: { empresaId_id: { empresaId: header.empresaId, id: detail.productoId } },
  });
  if (!product) throw new Error(`Producto ${detail.productoId} no encontrado`);

  const quantity = Number(detail.cantidad);
  const unitCost = Number(detail.costoUnitario);
  const totalCost = Number(detail.costoTotal);
  let kardexQuantity = header.tipoOperacion === 'SALIDA' ? -quantity : quantity;
  let effectiveTotalCost = header.tipoOperacion === 'SALIDA' ? -totalCost : totalCost;
  if (isReversal) {
    kardexQuantity = -kardexQuantity;
    effectiveTotalCost = -effectiveTotalCost;
  }

  const currentStock = Number(product.stockActual ?? 0);
  const currentAverageCost = Number(product.costoPromedio ?? 0);
  const newStock = currentStock + kardexQuantity;
  if (newStock < 0) throw new Error(`Stock insuficiente para producto ${product.nombre}`);

  let balanceTotalCost = currentStock * currentAverageCost + effectiveTotalCost;
  if (newStock <= 0.0001) balanceTotalCost = 0;
  const newAverageCost = newStock > 0 ? balanceTotalCost / newStock : currentAverageCost;
  const operation = isReversal ? `ANULACION ${header.tipoOperacion}` : header.tipoOperacion;

  await tx.kardex.create({
    data: {
      empresaId: header.empresaId,
      productoId: product.id,
      movimientoDetalleId: detail.id,
      tipoOperacion: operation,
      cantidad: kardexQuantity,
      costoUnitario: unitCost,
      costoTotal: effectiveTotalCost,
      saldoCantidad: newStock,
      saldoCostoUnitario: newAverageCost,
      saldoCostoTotal: balanceTotalCost,
    },
  });
  await tx.producto.update({
    where: { empresaId_id: { empresaId: header.empresaId, id: product.id } },
    data: { stockActual: newStock, costoPromedio: newAverageCost },
  });
}

export async function serializableTransaction<T>(operation: (tx: TransactionClient) => Promise<T>): Promise<T> {
  for (let attempt = 0; ; attempt++) {
    try {
      return await prisma.$transaction(operation, { isolationLevel: 'Serializable' });
    } catch (error) {
      const isConflict = typeof error === 'object' && error !== null && 'code' in error && error.code === 'P2034';
      if (!isConflict || attempt >= 2) throw error;
    }
  }
}
