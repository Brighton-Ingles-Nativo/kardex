import { randomUUID } from 'node:crypto';
import { prisma } from '../prisma.js';
import { predictCompanyStockRisk } from './stock-prediction.service.js';

export type StockAlertMessage = {
  id: string;
  empresaId: number;
  productoId: number;
  codigo: string;
  nombre: string;
  titulo: string;
  mensaje: string;
  probabilidad: number;
  horizonteDias: number;
};

let publish: ((empresaId: number, alerts: StockAlertMessage[]) => void) | undefined;
const pending = new Map<number, ReturnType<typeof setTimeout>>();
const running = new Map<number, Promise<StockAlertMessage[]>>();

export function listStockAlerts(empresaId: number): Promise<StockAlertMessage[]> {
  return prisma.stockAlert.findMany({
    where: { empresaId, activa: true },
    select: { id: true, empresaId: true, productoId: true, codigo: true, nombre: true, titulo: true, mensaje: true, probabilidad: true, horizonteDias: true },
    orderBy: [{ probabilidad: 'desc' }, { creadoEn: 'desc' }],
  });
}

export async function evaluateStockAlerts(empresaId: number): Promise<StockAlertMessage[]> {
  const existingRun = running.get(empresaId);
  if (existingRun) return existingRun;
  const task = (async () => {
    const predictions = await predictCompanyStockRisk(empresaId);
    const candidates = predictions.filter((prediction) => prediction.alertaCandidata
      && prediction.probabilidadAgotamiento !== null && prediction.horizonteEvaluacionDias !== null);
    await prisma.$transaction(async (tx) => {
      await tx.stockAlert.updateMany({
        where: { empresaId, activa: true, productoId: { notIn: candidates.map((prediction) => prediction.productoId) } },
        data: { activa: false },
      });
      for (const prediction of candidates) {
        const where = { empresaId_productoId: { empresaId, productoId: prediction.productoId } };
        const previous = await tx.stockAlert.findUnique({ where, select: { id: true, activa: true } });
        const probability = prediction.probabilidadAgotamiento!;
        const horizon = Math.max(1, prediction.horizonteEvaluacionDias!);
        const data = {
          codigo: prediction.codigo,
          nombre: prediction.nombre,
          titulo: 'Revisar reposición de stock',
          mensaje: `${prediction.nombre}: riesgo estimado de agotamiento del ${Math.round(probability * 100)} % en los próximos ${horizon} días. Stock actual: ${prediction.stockActual}.`,
          probabilidad: probability,
          horizonteDias: horizon,
          activa: true,
        };
        await tx.stockAlert.upsert({
          where,
          create: { ...data, empresaId, productoId: prediction.productoId },
          // Keep the ID throughout an alert episode to avoid repeated notifications.
          update: { ...data, ...(!previous?.activa ? { id: randomUUID(), creadoEn: new Date() } : {}) },
        });
      }
    });
    const alerts = await listStockAlerts(empresaId);
    publish?.(empresaId, alerts);
    return alerts;
  })();
  running.set(empresaId, task);
  try { return await task; } finally { running.delete(empresaId); }
}

export function queueStockAlertEvaluation(empresaId: number) {
  const prior = pending.get(empresaId);
  if (prior) clearTimeout(prior);
  const timer = setTimeout(() => {
    pending.delete(empresaId);
    // A mutation during a running calculation needs one more pass after that calculation.
    void (async () => {
      await running.get(empresaId)?.catch(() => {});
      await evaluateStockAlerts(empresaId);
    })().catch((error) => console.error('No se pudieron actualizar las alertas de stock:', error));
  }, 1000);
  timer.unref();
  pending.set(empresaId, timer);
}

export function startStockAlerts(onChange: NonNullable<typeof publish>) {
  publish = onChange;
  const runDaily = async () => {
    try {
      const companies = await prisma.empresa.findMany({ where: { activo: true }, select: { id: true } });
      for (const company of companies) await evaluateStockAlerts(company.id).catch((error) => console.error('Error al evaluar stock de empresa', company.id, error));
    } catch (error) {
      console.error('Error al preparar la evaluación de stock:', error);
    } finally {
      // Server-side daily prediction, without client polling or repeated HTTP requests.
      const tomorrow = new Date();
      tomorrow.setUTCDate(tomorrow.getUTCDate() + 1);
      tomorrow.setUTCHours(11, 0, 0, 0);
      setTimeout(() => { void runDaily(); }, tomorrow.getTime() - Date.now()).unref();
    }
  };
  void runDaily();
}
