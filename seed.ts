import 'dotenv/config';
import bcrypt from 'bcrypt';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from './src/generated/prisma/client';
import { createSeedRecords } from './prisma/seed-data';

const databaseUrl = process.env.DATABASE_URL;
if (!databaseUrl) throw new Error('DATABASE_URL es obligatorio para ejecutar el seed');

const parsedDatabaseUrl = new URL(databaseUrl);
const localHosts = new Set(['localhost', '127.0.0.1', '[::1]']);
const databaseName = decodeURIComponent(parsedDatabaseUrl.pathname.slice(1));
if (!localHosts.has(parsedDatabaseUrl.hostname) || databaseName !== 'kardex_db') {
  throw new Error('El seed solo se permite contra la base local kardex_db (localhost/127.0.0.1)');
}

const seedUserPassword = process.env.SEED_USER_PASSWORD;
if (!seedUserPassword) {
  throw new Error('Define SEED_USER_PASSWORD con la contraseña local del usuario de muestra antes de ejecutar el seed');
}

const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: databaseUrl }) });
const adminEmail = 'admin@kardex.com';
const adminPassword = 'Admin1234!';

function linkedId(map: Map<number, number>, sourceId: number | null | undefined, relation: string): number | null {
  if (sourceId === null || sourceId === undefined) return null;
  const id = map.get(sourceId);
  if (id === undefined) throw new Error(`No se encontró la fila relacionada para ${relation} (${sourceId})`);
  return id;
}

async function seed() {
  const passwordHash = await bcrypt.hash(seedUserPassword!, 10);
  const records = createSeedRecords(passwordHash);

  await prisma.$transaction(async (tx) => {
    const areaIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.areas) {
      const row = await tx.area.upsert({ where: { nombre: data.nombre }, create: data, update: data });
      areaIds.set(sourceId, row.id);
    }

    const centroCostoIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.centrosCosto) {
      const row = await tx.centroCosto.upsert({ where: { codigo: data.codigo }, create: data, update: data });
      centroCostoIds.set(sourceId, row.id);
    }

    const proyectoIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.proyectos) {
      const row = await tx.proyecto.upsert({ where: { nombre: data.nombre }, create: data, update: data });
      proyectoIds.set(sourceId, row.id);
    }

    for (const { id: _sourceId, ...data } of records.tiposComprobante) {
      await tx.tipoComprobante.upsert({ where: { nombre: data.nombre }, create: data, update: data });
    }
    for (const { id: _sourceId, ...data } of records.tiposExistencia) {
      await tx.tipoExistencia.upsert({ where: { codigoSunat: data.codigoSunat }, create: data, update: data });
    }
    for (const { id: _sourceId, ...data } of records.tiposOperacion) {
      await tx.tipoOperacion.upsert({ where: { codigoSunat: data.codigoSunat }, create: data, update: data });
    }
    for (const { id: _sourceId, ...data } of records.tiposTercero) {
      await tx.tipoTercero.upsert({ where: { nombre: data.nombre }, create: data, update: data });
    }
    for (const { id: _sourceId, ...data } of records.unidadesMedida) {
      await tx.unidadMedida.upsert({ where: { nombre: data.nombre }, create: data, update: data });
    }

    const permisoIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.permisos) {
      const row = await tx.permiso.upsert({
        where: { modulo_accion: { modulo: data.modulo, accion: data.accion } },
        create: data,
        update: { descripcion: data.descripcion },
      });
      permisoIds.set(sourceId, row.id);
    }

    const roleIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.roles) {
      const row = await tx.rol.upsert({ where: { nombre: data.nombre }, create: data, update: data });
      roleIds.set(sourceId, row.id);
    }
    const adminRole = await tx.rol.upsert({
      where: { nombre: 'SUPER_ADMIN' },
      create: { nombre: 'SUPER_ADMIN', descripcion: 'Acceso total al sistema', esSistema: true },
      update: { descripcion: 'Acceso total al sistema', esSistema: true },
    });

    const terceroIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.terceros) {
      const row = await tx.tercero.upsert({
        where: { documentoIdentidad: data.documentoIdentidad },
        create: data,
        update: data,
      });
      terceroIds.set(sourceId, row.id);
    }

    const usuarioIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.usuarios) {
      const row = await tx.usuario.upsert({ where: { email: data.email }, create: data, update: data });
      usuarioIds.set(sourceId, row.id);
    }

    const productoIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.productos) {
      const row = await tx.producto.upsert({ where: { codigo: data.codigo }, create: data, update: data });
      productoIds.set(sourceId, row.id);
    }

    for (const record of records.rolPermisos) {
      const rolId = linkedId(roleIds, record.rolId, 'rol-permiso.rolId');
      const permisoId = linkedId(permisoIds, record.permisoId, 'rol-permiso.permisoId');
      if (rolId === null || permisoId === null) throw new Error('La relación rol-permiso está incompleta');
      await tx.rolPermiso.upsert({
        where: { rolId_permisoId: { rolId, permisoId } },
        create: { rolId, permisoId },
        update: {},
      });
    }
    for (const record of records.usuarioRoles) {
      const usuarioId = linkedId(usuarioIds, record.usuarioId, 'usuario-rol.usuarioId');
      const rolId = linkedId(roleIds, record.rolId, 'usuario-rol.rolId');
      if (usuarioId === null || rolId === null) throw new Error('La relación usuario-rol está incompleta');
      await tx.usuarioRol.upsert({
        where: { usuarioId_rolId: { usuarioId, rolId } },
        create: { usuarioId, rolId },
        update: {},
      });
    }

    const adminPasswordHash = await bcrypt.hash(adminPassword, 10);
    const admin = await tx.usuario.upsert({
      where: { email: adminEmail },
      create: {
        nombre: 'Administrador',
        email: adminEmail,
        passwordHash: adminPasswordHash,
        activo: true,
      },
      update: {
        nombre: 'Administrador',
        passwordHash: adminPasswordHash,
        activo: true,
      },
    });
    await tx.usuarioRol.upsert({
      where: { usuarioId_rolId: { usuarioId: admin.id, rolId: adminRole.id } },
      create: { usuarioId: admin.id, rolId: adminRole.id },
      update: {},
    });
    const permissions = await tx.permiso.findMany({ select: { id: true } });
    await tx.rolPermiso.createMany({
      data: permissions.map(({ id }) => ({ rolId: adminRole.id, permisoId: id })),
      skipDuplicates: true,
    });

    const movimientoIds = new Map<number, number>();
    for (const record of records.movimientosCabecera) {
      const { id: sourceId, ...source } = record;
      const data = {
        ...source,
        terceroId: linkedId(terceroIds, source.terceroId, 'movimiento.terceroId'),
        areaId: linkedId(areaIds, source.areaId, 'movimiento.areaId'),
        proyectoId: linkedId(proyectoIds, source.proyectoId, 'movimiento.proyectoId'),
        centroCostoId: linkedId(centroCostoIds, source.centroCostoId, 'movimiento.centroCostoId'),
        usuarioId: linkedId(usuarioIds, source.usuarioId, 'movimiento.usuarioId'),
      };
      const existing = await tx.movimientoCabecera.findFirst({
        where: {
          fecha: data.fecha,
          tipoOperacion: data.tipoOperacion,
          tipoComprobante: data.tipoComprobante,
          numeroComprobante: data.numeroComprobante,
          serieComprobante: data.serieComprobante,
          terceroId: data.terceroId,
          areaId: data.areaId,
          proyectoId: data.proyectoId,
          centroCostoId: data.centroCostoId,
          usuarioId: data.usuarioId,
          observaciones: data.observaciones,
        },
        select: { id: true },
      });
      const row = existing
        ? await tx.movimientoCabecera.update({ where: { id: existing.id }, data })
        : await tx.movimientoCabecera.create({ data });
      movimientoIds.set(sourceId, row.id);
    }

    const detalleIds = new Map<number, number>();
    for (const record of records.movimientosDetalle) {
      const { id: sourceId, ...source } = record;
      const data = {
        ...source,
        cabeceraId: linkedId(movimientoIds, source.cabeceraId, 'movimiento-detalle.cabeceraId'),
        productoId: linkedId(productoIds, source.productoId, 'movimiento-detalle.productoId'),
      };
      const existing = await tx.movimientoDetalle.findFirst({
        where: {
          cabeceraId: data.cabeceraId,
          productoId: data.productoId,
          cantidad: data.cantidad,
          precioUnitario: data.precioUnitario,
          costoTotal: data.costoTotal,
        },
        select: { id: true },
      });
      const row = existing
        ? await tx.movimientoDetalle.update({ where: { id: existing.id }, data })
        : await tx.movimientoDetalle.create({ data });
      detalleIds.set(sourceId, row.id);
    }

    for (const record of records.kardex) {
      const { id: _sourceId, ...source } = record;
      const data = {
        ...source,
        productoId: linkedId(productoIds, source.productoId, 'kardex.productoId'),
        movimientoDetalleId: linkedId(detalleIds, source.movimientoDetalleId, 'kardex.movimientoDetalleId'),
      };
      const existing = await tx.kardex.findFirst({
        where: {
          productoId: data.productoId,
          movimientoDetalleId: data.movimientoDetalleId,
          fecha: data.fecha,
          tipoOperacion: data.tipoOperacion,
          cantidad: data.cantidad,
          costoTotal: data.costoTotal,
        },
        select: { id: true },
      });
      if (existing) await tx.kardex.update({ where: { id: existing.id }, data });
      else await tx.kardex.create({ data });
    }
  });

  console.log('Seed aplicado con Prisma a las 19 tablas.');
  console.log('Los IDs se generan en la base, las relaciones se resuelven por sus claves únicas y el refresh token queda vencido.');
  console.log(`Usuario administrador: ${adminEmail} / ${adminPassword}`);
}

seed()
  .catch((error: unknown) => {
    console.error('No se pudo aplicar el seed:', error);
    process.exitCode = 1;
  })
  .finally(async () => prisma.$disconnect());
