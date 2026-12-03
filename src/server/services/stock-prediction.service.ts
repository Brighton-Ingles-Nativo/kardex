import { prisma } from '../prisma.js';

const HISTORY_WEEKS = 104;
const WEEK_MS = 7 * 24 * 60 * 60 * 1000;
const DAY_MS = 24 * 60 * 60 * 1000;
const SIMULATIONS = 1000;
const DEMAND_SIZE_ALPHA = 0.2;
const DEMAND_PROBABILITY_BETA = 0.2;
const INITIAL_ALERT_RISK = 0.7;
const NON_DEMAND_OUTFLOW_CODES = new Set(['06', '99']);
const NON_REPLENISHMENT_INFLOW_CODES = new Set(['05', '16', '99']);

type KardexHistoryRow = {
  productoId: number | null;
  fecha: Date | null;
  tipoOperacion: string;
  cantidad: number;
  movimientoDetalle: {
    cabeceraId: number | null;
    cabecera: { estado: string | null; codigoOperacionSunat: string | null } | null;
  } | null;
};

type ProductInput = {
  id: number;
  codigo: string;
  nombre: string;
  stockActual: number | null;
};

type Confidence = 'BAJA' | 'MEDIA' | 'ALTA';
type HorizonSource = 'REPOSICIONES' | 'CONSUMO' | null;

export type StockPrediction = {
  productoId: number;
  codigo: string;
  nombre: string;
  stockActual: number;
  probabilidadAgotamiento: number | null;
  consumoEsperadoSemanal: number | null;
  horizonteEvaluacionDias: number | null;
  umbralProbabilidadAlerta: number;
  diasHastaAgotamientoMediano: number | null;
  origenHorizonte: HorizonSource;
  semanasConConsumo: number;
  intervalosReposicion: number;
  calidadDatos: Confidence;
  estadoPrediccion: 'CALCULADA' | 'SIN_CONSUMO_HISTORICO' | 'HISTORIAL_INSUFICIENTE';
  alertaCandidata: boolean;
};

type LedgerEvent = {
  fecha: Date;
  tipoOperacion: string;
  cantidad: number;
  cabeceraId: number | null;
  estadoMovimiento: string | null;
  codigoOperacionSunat: string | null;
};

function median(values: number[]): number | null {
  if (values.length === 0) return null;
  const sorted = [...values].sort((left, right) => left - right);
  const middle = Math.floor(sorted.length / 2);
  return sorted.length % 2 === 0
    ? (sorted[middle - 1] + sorted[middle]) / 2
    : sorted[middle];
}

function mondayOfUtcWeek(date: Date): Date {
  const monday = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
  const daysSinceMonday = (monday.getUTCDay() + 6) % 7;
  monday.setUTCDate(monday.getUTCDate() - daysSinceMonday);
  return monday;
}

function estimateDemand(weeklyDemand: number[]) {
  const firstDemandIndex = weeklyDemand.findIndex((quantity) => quantity > 0);
  if (firstDemandIndex < 0) return null;

  let probability = 1 / (firstDemandIndex + 1);
  let size = weeklyDemand[firstDemandIndex];
  for (let index = firstDemandIndex + 1; index < weeklyDemand.length; index++) {
    const hasDemand = weeklyDemand[index] > 0;
    probability += DEMAND_PROBABILITY_BETA * (Number(hasDemand) - probability);
    if (hasDemand) size += DEMAND_SIZE_ALPHA * (weeklyDemand[index] - size);
  }

  return {
    probability: Math.max(0, Math.min(1, probability)),
    size: Math.max(0, size),
    positiveSizes: weeklyDemand.filter((quantity) => quantity > 0),
  };
}

function seededRandom(seedText: string): () => number {
  let seed = 2166136261;
  for (let index = 0; index < seedText.length; index++) {
    seed = Math.imul(seed ^ seedText.charCodeAt(index), 16777619);
  }
  return () => {
    seed += 0x6D2B79F5;
    let value = seed;
    value = Math.imul(value ^ (value >>> 15), value | 1);
    value ^= value + Math.imul(value ^ (value >>> 7), value | 61);
    return ((value ^ (value >>> 14)) >>> 0) / 4294967296;
  };
}

function simulateStockoutRisk(input: {
  empresaId: number;
  productId: number;
  stock: number;
  horizonDays: number;
  demand: NonNullable<ReturnType<typeof estimateDemand>>;
  today: Date;
}) {
  const weeksToForecast = Math.max(1, Math.ceil(input.horizonDays / 7));
  const positiveMean = input.demand.positiveSizes.reduce((sum, value) => sum + value, 0)
    / input.demand.positiveSizes.length;
  const random = seededRandom(`${input.empresaId}:${input.productId}:${input.today.toISOString().slice(0, 10)}`);
  let stockoutCount = 0;
  const stockoutDays: number[] = [];

  for (let simulation = 0; simulation < SIMULATIONS; simulation++) {
    let stock = input.stock;
    let demandProbability = input.demand.probability;
    let smoothedDemandSize = input.demand.size;

    for (let week = 0; week < weeksToForecast; week++) {
      const demandOccurs = random() < demandProbability;
      demandProbability += DEMAND_PROBABILITY_BETA * (Number(demandOccurs) - demandProbability);

      if (demandOccurs) {
        const historicalSize = input.demand.positiveSizes[
          Math.min(input.demand.positiveSizes.length - 1, Math.floor(random() * input.demand.positiveSizes.length))
        ];
        const quantity = historicalSize * (smoothedDemandSize / positiveMean);
        stock -= quantity;
        smoothedDemandSize += DEMAND_SIZE_ALPHA * (quantity - smoothedDemandSize);
      }

      if (stock <= 0) {
        stockoutCount++;
        stockoutDays.push(Math.min(input.horizonDays, (week + 1) * 7));
        break;
      }
    }
  }

  return {
    probability: stockoutCount / SIMULATIONS,
    medianDaysUntilStockout: median(stockoutDays),
    expectedWeeklyDemand: input.demand.probability * input.demand.size,
  };
}

function confidenceFor(positiveWeeks: number, replenishmentIntervals: number): Confidence {
  if (positiveWeeks >= 12 && replenishmentIntervals >= 3) return 'ALTA';
  if (positiveWeeks >= 4 && (replenishmentIntervals >= 1 || positiveWeeks >= 8)) return 'MEDIA';
  return 'BAJA';
}

function makePrediction(
  empresaId: number,
  product: ProductInput,
  events: LedgerEvent[],
  windowStart: Date,
  weekCount: number,
  today: Date,
): StockPrediction {
  const weeklyDemand = Array.from({ length: weekCount }, () => 0);
  const currentWeekStart = mondayOfUtcWeek(today).getTime();
  const replenishments = new Map<string, Date>();

  for (const event of events) {
    if (event.estadoMovimiento && !['CONFIRMADO', 'SOLICITUD_ANULACION'].includes(event.estadoMovimiento)) continue;

    if (event.tipoOperacion === 'SALIDA' && !NON_DEMAND_OUTFLOW_CODES.has(event.codigoOperacionSunat ?? '')) {
      const eventTime = event.fecha.getTime();
      const weekIndex = Math.floor((eventTime - windowStart.getTime()) / WEEK_MS);
      // The current week is partial and is already reflected in stockActual.
      if (weekIndex >= 0 && weekIndex < weekCount && eventTime < currentWeekStart) {
        weeklyDemand[weekIndex] += Math.abs(event.cantidad);
      }
    }

    if (
      event.tipoOperacion === 'ENTRADA'
      && event.cantidad > 0
      && !NON_REPLENISHMENT_INFLOW_CODES.has(event.codigoOperacionSunat ?? '')
    ) {
      const key = event.cabeceraId === null
        ? `fecha:${event.fecha.toISOString().slice(0, 10)}`
        : `movimiento:${event.cabeceraId}`;
      const priorDate = replenishments.get(key);
      if (!priorDate || event.fecha < priorDate) replenishments.set(key, event.fecha);
    }
  }

  const positiveWeekIndexes = weeklyDemand.flatMap((quantity, index) => quantity > 0 ? [index] : []);
  const demandIntervalsDays = positiveWeekIndexes.slice(1).map((week, index) => (week - positiveWeekIndexes[index]) * 7);
  const replenishmentDates = [...replenishments.values()].sort((left, right) => left.getTime() - right.getTime());
  const replenishmentIntervalsDays = replenishmentDates.slice(1).map((date, index) =>
    (date.getTime() - replenishmentDates[index].getTime()) / DAY_MS,
  ).filter((interval) => interval > 0);

  const medianReplenishmentDays = median(replenishmentIntervalsDays);
  const medianDemandIntervalDays = median(demandIntervalsDays);
  const horizonDays = medianReplenishmentDays ?? medianDemandIntervalDays;
  const horizonSource: HorizonSource = medianReplenishmentDays !== null
    ? 'REPOSICIONES'
    : medianDemandIntervalDays !== null ? 'CONSUMO' : null;
  const demand = estimateDemand(weeklyDemand);
  const quality = confidenceFor(positiveWeekIndexes.length, replenishmentIntervalsDays.length);

  const base = {
    productoId: product.id,
    codigo: product.codigo,
    nombre: product.nombre,
    stockActual: Number(product.stockActual ?? 0),
    horizonteEvaluacionDias: horizonDays === null ? null : Math.round(horizonDays),
    umbralProbabilidadAlerta: INITIAL_ALERT_RISK,
    origenHorizonte: horizonSource,
    semanasConConsumo: positiveWeekIndexes.length,
    intervalosReposicion: replenishmentIntervalsDays.length,
    calidadDatos: quality,
  };

  if (!demand) {
    return {
      ...base,
      probabilidadAgotamiento: null,
      consumoEsperadoSemanal: null,
      diasHastaAgotamientoMediano: null,
      estadoPrediccion: 'SIN_CONSUMO_HISTORICO',
      alertaCandidata: false,
    };
  }

  if (horizonDays === null) {
    return {
      ...base,
      probabilidadAgotamiento: null,
      consumoEsperadoSemanal: Number((demand.probability * demand.size).toFixed(3)),
      diasHastaAgotamientoMediano: null,
      estadoPrediccion: 'HISTORIAL_INSUFICIENTE',
      alertaCandidata: false,
    };
  }

  const risk = simulateStockoutRisk({
    empresaId,
    productId: product.id,
    stock: base.stockActual,
    horizonDays,
    demand,
    today,
  });
  return {
    ...base,
    probabilidadAgotamiento: Number(risk.probability.toFixed(3)),
    consumoEsperadoSemanal: Number(risk.expectedWeeklyDemand.toFixed(3)),
    diasHastaAgotamientoMediano: risk.medianDaysUntilStockout,
    estadoPrediccion: 'CALCULADA',
    alertaCandidata: quality !== 'BAJA' && risk.probability >= INITIAL_ALERT_RISK,
  };
}

export async function predictCompanyStockRisk(empresaId: number, today = new Date()): Promise<StockPrediction[]> {
  const currentWeekStart = mondayOfUtcWeek(today);
  const windowStart = new Date(currentWeekStart.getTime() - HISTORY_WEEKS * WEEK_MS);
  const [products, ledgerRows] = await Promise.all([
    prisma.producto.findMany({
      where: { empresaId },
      select: { id: true, codigo: true, nombre: true, stockActual: true },
      orderBy: { id: 'asc' },
    }),
    prisma.kardex.findMany({
      where: { empresaId, productoId: { not: null }, fecha: { gte: windowStart, lte: today } },
      select: {
        productoId: true,
        fecha: true,
        tipoOperacion: true,
        cantidad: true,
        movimientoDetalle: {
          select: {
            cabeceraId: true,
            cabecera: { select: { estado: true, codigoOperacionSunat: true } },
          },
        },
      },
      orderBy: { fecha: 'asc' },
    }),
  ]);

  const weekCount = HISTORY_WEEKS;
  const eventsByProduct = new Map<number, LedgerEvent[]>();
  for (const row of ledgerRows as KardexHistoryRow[]) {
    if (row.productoId === null || row.fecha === null) continue;
    const events = eventsByProduct.get(row.productoId) ?? [];
    events.push({
      fecha: row.fecha,
      tipoOperacion: row.tipoOperacion,
      cantidad: Number(row.cantidad),
      cabeceraId: row.movimientoDetalle?.cabeceraId ?? null,
      estadoMovimiento: row.movimientoDetalle?.cabecera?.estado ?? null,
      codigoOperacionSunat: row.movimientoDetalle?.cabecera?.codigoOperacionSunat ?? null,
    });
    eventsByProduct.set(row.productoId, events);
  }

  return products.map((product) => makePrediction(
    empresaId,
    product,
    eventsByProduct.get(product.id) ?? [],
    windowStart,
    weekCount,
    today,
  ));
}
