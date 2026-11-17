import 'dotenv/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client';

const connectionString = process.env.DATABASE_URL;
if (!connectionString) throw new Error('DATABASE_URL es obligatorio para ejecutar esta reparación');

const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString }) });

async function repair() {
  const invalidRows = await prisma.tipoExistencia.findMany({
    where: { codigoSunat: 'undefined' },
    orderBy: { id: 'asc' },
  });
  const codes = (await prisma.tipoExistencia.findMany({ select: { codigoSunat: true } }))
    .map(({ codigoSunat }) => codigoSunat)
    .filter((code) => /^\d+$/.test(code))
    .sort((a, b) => b.localeCompare(a));

  let nextCode = codes.length ? Number.parseInt(codes[0], 10) + 1 : 1;
  for (const row of invalidRows) {
    await prisma.tipoExistencia.update({
      where: { id: row.id },
      data: { codigoSunat: String(nextCode++).padStart(2, '0') },
    });
  }

  console.log(`Códigos de existencia corregidos: ${invalidRows.length}`);
}

repair()
  .catch((error: unknown) => {
    console.error('No se pudo reparar los códigos:', error);
    process.exitCode = 1;
  })
  .finally(async () => prisma.$disconnect());
