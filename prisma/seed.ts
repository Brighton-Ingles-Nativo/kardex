import 'dotenv/config';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient, type Prisma } from '../src/generated/prisma/client';

type SeedRow<T> = T & { id: number };
type CompanyRow<T extends { empresaId: number }> = Omit<T, 'empresaId'>;

type SeedRecords = {
  areas: SeedRow<CompanyRow<Prisma.AreaUncheckedCreateInput>>[];
  centrosCosto: SeedRow<CompanyRow<Prisma.CentroCostoUncheckedCreateInput>>[];
  kardex: SeedRow<CompanyRow<Prisma.KardexUncheckedCreateInput>>[];
  movimientosCabecera: SeedRow<CompanyRow<Prisma.MovimientoCabeceraUncheckedCreateInput>>[];
  movimientosDetalle: SeedRow<CompanyRow<Prisma.MovimientoDetalleUncheckedCreateInput>>[];
  permisos: SeedRow<Prisma.PermisoUncheckedCreateInput>[];
  productos: SeedRow<CompanyRow<Prisma.ProductoUncheckedCreateInput>>[];
  proyectos: SeedRow<CompanyRow<Prisma.ProyectoUncheckedCreateInput>>[];
  refreshTokens: SeedRow<Prisma.RefreshTokenUncheckedCreateInput>[];
  rolPermisos: { rolId: number; permisoId: number }[];
  roles: SeedRow<Omit<Prisma.RolUncheckedCreateInput, 'empresaId'>>[];
  terceros: SeedRow<CompanyRow<Prisma.TerceroUncheckedCreateInput>>[];
  tiposComprobante: SeedRow<CompanyRow<Prisma.TipoComprobanteUncheckedCreateInput>>[];
  tiposExistencia: SeedRow<CompanyRow<Prisma.TipoExistenciaUncheckedCreateInput>>[];
  tiposOperacion: SeedRow<CompanyRow<Prisma.TipoOperacionUncheckedCreateInput>>[];
  tiposTercero: SeedRow<CompanyRow<Prisma.TipoTerceroUncheckedCreateInput>>[];
  unidadesMedida: SeedRow<CompanyRow<Prisma.UnidadMedidaUncheckedCreateInput>>[];
  usuarioRoles: { usuarioId: number; rolId: number }[];
  usuarios: SeedRow<Prisma.UsuarioUncheckedCreateInput>[];
};

const integerColumns = new Set(['id']);
const floatColumns = new Set([
  'cantidad',
  'precio_unitario',
  'porcentaje_descuento',
  'porcentaje_impuesto',
  'costo_unitario',
  'costo_total',
  'stock_actual',
  'costo_promedio',
  'stock_minimo',
  'tipo_cambio',
  'saldo_cantidad',
  'saldo_costo_unitario',
  'saldo_costo_total',
]);
const booleanColumns = new Set(['activo', 'es_sistema']);
const dateColumns = new Set(['fecha', 'creado_en', 'ultimo_login', 'expira_en']);

function decodeCopyField(raw: string): string | null {
  if (raw === '\\N') return null;

  let decoded = '';
  for (let index = 0; index < raw.length; index += 1) {
    const character = raw[index];
    if (character !== '\\') {
      decoded += character;
      continue;
    }

    const next = raw[index + 1];
    if (next === undefined) {
      decoded += '\\';
      continue;
    }
    index += 1;

    const escapes: Record<string, string> = {
      b: '\b',
      f: '\f',
      n: '\n',
      r: '\r',
      t: '\t',
      v: '\v',
      '\\': '\\',
    };
    if (escapes[next] !== undefined) {
      decoded += escapes[next];
      continue;
    }

    if (next === 'x') {
      let hex = '';
      while (hex.length < 2 && /^[0-9a-f]$/i.test(raw[index + 1] ?? '')) {
        hex += raw[index + 1];
        index += 1;
      }
      decoded += hex ? String.fromCharCode(Number.parseInt(hex, 16)) : 'x';
      continue;
    }

    if (/[0-7]/.test(next)) {
      let octal = next;
      while (octal.length < 3 && /[0-7]/.test(raw[index + 1] ?? '')) {
        octal += raw[index + 1];
        index += 1;
      }
      decoded += String.fromCharCode(Number.parseInt(octal, 8));
      continue;
    }

    decoded += next;
  }

  return decoded;
}

function parseCopyValue(column: string, raw: string): unknown {
  const value = decodeCopyField(raw);
  if (value === null) return null;

  if (integerColumns.has(column) || column.endsWith('_id')) return Number(value);
  if (floatColumns.has(column)) return Number(value);
  if (booleanColumns.has(column)) return value === 't' || value === 'true';
  if (dateColumns.has(column)) return new Date(value);

  return value;
}

function toPropertyName(column: string): string {
  return column.replace(/_([a-z])/g, (_match, character: string) => character.toUpperCase());
}

function parseCopyTables(sql: string): Map<string, Array<Record<string, unknown>>> {
  const tables = new Map<string, Array<Record<string, unknown>>>();
  const headerPattern = /^COPY public\.([a-z][a-z0-9_]*) \(([^)]+)\) FROM stdin;$/gm;
  let header: RegExpExecArray | null;

  while ((header = headerPattern.exec(sql)) !== null) {
    const tableName = header[1];
    const columns = header[2].split(',').map((column) => column.trim());
    const rows: Array<Record<string, unknown>> = [];
    let position = headerPattern.lastIndex;

    if (sql[position] === '\r') position += 1;
    if (sql[position] === '\n') position += 1;

    while (position <= sql.length) {
      const lineEnd = sql.indexOf('\n', position);
      const end = lineEnd === -1 ? sql.length : lineEnd;
      const line = sql.slice(position, end).replace(/\r$/, '');
      position = lineEnd === -1 ? sql.length + 1 : lineEnd + 1;

      if (line === '\\.') break;

      const values = line.split('\t');
      if (values.length !== columns.length) {
        throw new Error(
          'La tabla ' + tableName + ' tiene una fila con ' + values.length +
          ' campos; se esperaban ' + columns.length + '.',
        );
      }

      const row: Record<string, unknown> = {};
      columns.forEach((column, index) => {
        row[toPropertyName(column)] = parseCopyValue(column, values[index]);
      });
      rows.push(row);
    }

    tables.set(tableName, rows);
    headerPattern.lastIndex = position;
  }

  return tables;
}

async function loadSeedRecords(): Promise<SeedRecords> {
  const backupPath = fileURLToPath(new URL('../bakup12nov.sql', import.meta.url));
  const sql = await readFile(backupPath, 'utf8');
  const tables = parseCopyTables(sql);

  function rows<T>(tableName: string): T[] {
    const tableRows = tables.get(tableName);
    if (!tableRows) throw new Error('No se encontró COPY public.' + tableName + ' en bakup12nov.sql');
    return tableRows as T[];
  }

  return {
    areas: rows('areas'),
    centrosCosto: rows('centros_costo'),
    kardex: rows('kardex'),
    movimientosCabecera: rows('movimientos_cabecera'),
    movimientosDetalle: rows('movimientos_detalle'),
    permisos: rows('permisos'),
    productos: rows('productos'),
    proyectos: rows('proyectos'),
    refreshTokens: rows('refresh_tokens'),
    rolPermisos: rows('rol_permisos'),
    roles: rows('roles'),
    terceros: rows('terceros'),
    tiposComprobante: rows('tipos_comprobante'),
    tiposExistencia: rows('tipos_existencia'),
    tiposOperacion: rows('tipos_operacion'),
    tiposTercero: rows('tipos_tercero'),
    unidadesMedida: rows('unidades_medida'),
    usuarioRoles: rows('usuario_roles'),
    usuarios: rows('usuarios'),
  };
}

const databaseUrl = process.env.DATABASE_URL;
if (!databaseUrl) throw new Error('DATABASE_URL es obligatorio para ejecutar el seed');

const parsedDatabaseUrl = new URL(databaseUrl);
const localHosts = new Set(['localhost', '127.0.0.1', '[::1]']);
const databaseName = decodeURIComponent(parsedDatabaseUrl.pathname.slice(1));
const replaceDatabaseFromBackup = process.env.IMPORTAR_DATOS === 'true';
if (!replaceDatabaseFromBackup && (!localHosts.has(parsedDatabaseUrl.hostname) || databaseName !== 'kardex_db')) {
  throw new Error('El seed solo se permite contra la base local kardex_db (localhost/127.0.0.1)');
}

const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: databaseUrl }) });
const adminEmail = 'admin@kardex.com';

function linkedId(map: Map<number, number>, sourceId: number | null | undefined, relation: string): number | null {
  if (sourceId === null || sourceId === undefined) return null;
  const id = map.get(sourceId);
  if (id === undefined) throw new Error(`No se encontró la fila relacionada para ${relation} (${sourceId})`);
  return id;
}

function companyRoleKey(empresaId: number, sourceRoleId: number): string {
  return `${empresaId}:${sourceRoleId}`;
}

async function seed() {
  const records = await loadSeedRecords();
  let skippedOrphanUserRoles = 0;

  await prisma.$transaction(async (tx) => {
    if (replaceDatabaseFromBackup) {
      const resetSql = [
        'TRUNCATE TABLE',
        '"areas", "centros_costo", "kardex", "movimientos_cabecera",',
        '"movimientos_detalle", "permisos", "productos", "codigos_producto",',
        '"proyectos", "refresh_tokens", "rol_permisos", "roles", "terceros",',
        '"tipos_comprobante", "tipos_existencia", "tipos_operacion", "tipos_tercero",',
        '"unidades_medida", "usuario_empresa_roles", "usuarios_empresas",',
        '"usuarios", "user_sessions", "empresas"',
        'RESTART IDENTITY CASCADE',
      ].join(' ');
      await tx.$executeRawUnsafe(resetSql);
    }

    const palma = await tx.empresa.upsert({
      where: { codigo: 'PALMA_DEL_RIO' },
      create: { codigo: 'PALMA_DEL_RIO', nombre: 'Palma del Río' },
      update: {},
    });
    const brighton = await tx.empresa.upsert({
      where: { codigo: 'BRIGHTON' },
      create: { codigo: 'BRIGHTON', nombre: 'Brighton' },
      update: {},
    });
    const companies = [palma, brighton];
    const companyId = palma.id;

    const productCodeBases = [
      { codigo: 'ACT', nombre: 'ACTIVOS', esActivo: false },
      { codigo: 'CON', nombre: 'CONSUMIBLES', esActivo: false },
      { codigo: 'PRO', nombre: 'PROYECTOS', esActivo: false },
      { codigo: 'MKT', nombre: 'MARKETING', esActivo: false },
    ];
    await tx.codigoProducto.createMany({
      data: companies.flatMap((company) => productCodeBases.map((base) => ({
        ...base,
        empresaId: company.id,
        estado: true,
      }))),
      skipDuplicates: true,
    });

    const areaIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.areas) {
      const row = await tx.area.upsert({
        where: { empresaId_nombre: { empresaId: companyId, nombre: data.nombre } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
      areaIds.set(sourceId, row.id);
    }

    const centroCostoIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.centrosCosto) {
      const row = await tx.centroCosto.upsert({
        where: { empresaId_codigo: { empresaId: companyId, codigo: data.codigo } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
      centroCostoIds.set(sourceId, row.id);
    }

    const proyectoIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.proyectos) {
      const row = await tx.proyecto.upsert({
        where: { empresaId_nombre: { empresaId: companyId, nombre: data.nombre } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
      proyectoIds.set(sourceId, row.id);
    }

    for (const { id: _sourceId, ...data } of records.tiposComprobante) {
      await tx.tipoComprobante.upsert({
        where: { empresaId_nombre: { empresaId: companyId, nombre: data.nombre } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
    }
    for (const { id: _sourceId, ...data } of records.tiposExistencia) {
      await tx.tipoExistencia.upsert({
        where: { empresaId_codigoSunat: { empresaId: companyId, codigoSunat: data.codigoSunat } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
    }
    for (const { id: _sourceId, ...data } of records.tiposOperacion) {
      await tx.tipoOperacion.upsert({
        where: { empresaId_codigoSunat: { empresaId: companyId, codigoSunat: data.codigoSunat } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
    }
    for (const { id: _sourceId, ...data } of records.tiposTercero) {
      await tx.tipoTercero.upsert({
        where: { empresaId_nombre: { empresaId: companyId, nombre: data.nombre } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
    }
    for (const { id: _sourceId, ...data } of records.unidadesMedida) {
      await tx.unidadMedida.upsert({
        where: { empresaId_nombre: { empresaId: companyId, nombre: data.nombre } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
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

    const roleIds = new Map<string, number>();
    for (const { id: sourceId, ...data } of records.roles) {
      for (const company of companies) {
        const row = await tx.rol.upsert({
          where: { empresaId_nombre: { empresaId: company.id, nombre: data.nombre } },
          create: { ...data, empresaId: company.id },
          update: data,
        });
        roleIds.set(companyRoleKey(company.id, sourceId), row.id);
      }
    }

    const adminRoles = new Map<number, number>();
    for (const company of companies) {
      const role = await tx.rol.upsert({
        where: { empresaId_nombre: { empresaId: company.id, nombre: 'SUPER_ADMIN' } },
        create: { empresaId: company.id, nombre: 'SUPER_ADMIN', descripcion: 'Acceso total al sistema', esSistema: true },
        update: { descripcion: 'Acceso total al sistema', esSistema: true },
      });
      adminRoles.set(company.id, role.id);
    }

    const terceroIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.terceros) {
      const row = await tx.tercero.upsert({
        where: { empresaId_documentoIdentidad: { empresaId: companyId, documentoIdentidad: data.documentoIdentidad } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
      terceroIds.set(sourceId, row.id);
    }

    const usuarioIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.usuarios) {
      const row = await tx.usuario.upsert({ where: { email: data.email }, create: data, update: data });
      usuarioIds.set(sourceId, row.id);
      for (const company of companies) {
        await tx.usuarioEmpresa.upsert({
          where: { usuarioId_empresaId: { usuarioId: row.id, empresaId: company.id } },
          create: { usuarioId: row.id, empresaId: company.id },
          update: { activo: true },
        });
      }
    }

    for (const { id: _sourceId, ...data } of records.refreshTokens) {
      await tx.refreshToken.create({
        data: {
          ...data,
          usuarioId: linkedId(usuarioIds, data.usuarioId, 'refresh-token.usuarioId'),
        },
      });
    }

    const productoIds = new Map<number, number>();
    for (const { id: sourceId, ...data } of records.productos) {
      const row = await tx.producto.upsert({
        where: { empresaId_codigo: { empresaId: companyId, codigo: data.codigo } },
        create: { ...data, empresaId: companyId },
        update: data,
      });
      productoIds.set(sourceId, row.id);
    }

    for (const record of records.rolPermisos) {
      const permisoId = linkedId(permisoIds, record.permisoId, 'rol-permiso.permisoId');
      if (permisoId === null) throw new Error('La relación rol-permiso está incompleta');
      for (const company of companies) {
        const rolId = roleIds.get(companyRoleKey(company.id, record.rolId));
        if (rolId === undefined) throw new Error(`No se encontró el rol ${record.rolId} para ${company.codigo}`);
        await tx.rolPermiso.upsert({
          where: { empresaId_rolId_permisoId: { empresaId: company.id, rolId, permisoId } },
          create: { empresaId: company.id, rolId, permisoId },
          update: {},
        });
      }
    }

    for (const record of records.usuarioRoles) {
      const usuarioId = usuarioIds.get(record.usuarioId);
      if (usuarioId === undefined) {
        skippedOrphanUserRoles += 1;
        continue;
      }
      for (const company of companies) {
        const rolId = roleIds.get(companyRoleKey(company.id, record.rolId));
        if (rolId === undefined) throw new Error(`No se encontró el rol ${record.rolId} para ${company.codigo}`);
        await tx.usuarioEmpresaRol.upsert({
          where: { usuarioId_empresaId_rolId: { usuarioId, empresaId: company.id, rolId } },
          create: { usuarioId, empresaId: company.id, rolId },
          update: {},
        });
      }
    }

    const admin = await tx.usuario.findUnique({
      where: { email: adminEmail },
      select: { id: true },
    });
    if (!admin) throw new Error('El respaldo SQL no contiene la cuenta administradora requerida.');
    const permissions = await tx.permiso.findMany({ select: { id: true } });
    for (const company of companies) {
      const adminRoleId = adminRoles.get(company.id)!;
      await tx.usuarioEmpresa.upsert({
        where: { usuarioId_empresaId: { usuarioId: admin.id, empresaId: company.id } },
        create: { usuarioId: admin.id, empresaId: company.id },
        update: { activo: true },
      });
      await tx.usuarioEmpresaRol.upsert({
        where: { usuarioId_empresaId_rolId: { usuarioId: admin.id, empresaId: company.id, rolId: adminRoleId } },
        create: { usuarioId: admin.id, empresaId: company.id, rolId: adminRoleId },
        update: {},
      });
      await tx.rolPermiso.createMany({
        data: permissions.map(({ id }) => ({ empresaId: company.id, rolId: adminRoleId, permisoId: id })),
        skipDuplicates: true,
      });
    }

    const movimientoIds = new Map<number, number>();
    for (const record of records.movimientosCabecera) {
      const { id: sourceId, ...source } = record;
      const data = {
        ...source,
        empresaId: companyId,
        terceroId: linkedId(terceroIds, source.terceroId, 'movimiento.terceroId'),
        areaId: linkedId(areaIds, source.areaId, 'movimiento.areaId'),
        proyectoId: linkedId(proyectoIds, source.proyectoId, 'movimiento.proyectoId'),
        centroCostoId: linkedId(centroCostoIds, source.centroCostoId, 'movimiento.centroCostoId'),
        usuarioId: linkedId(usuarioIds, source.usuarioId, 'movimiento.usuarioId'),
      };
      const existing = await tx.movimientoCabecera.findFirst({
        where: {
          empresaId: companyId,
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
      const row = !replaceDatabaseFromBackup && existing
        ? await tx.movimientoCabecera.update({ where: { empresaId_id: { empresaId: companyId, id: existing.id } }, data })
        : await tx.movimientoCabecera.create({ data });
      movimientoIds.set(sourceId, row.id);
    }

    const detalleIds = new Map<number, number>();
    const existingDetailsByNaturalKey = new Map<string, Array<{ id: number }>>();
    const detailOccurrencesByNaturalKey = new Map<string, number>();
    const sourceHeaders = new Map(records.movimientosCabecera.map((header) => [header.id, header]));
    const sourceProductNames = new Map(records.productos.map((product) => [product.id, product.nombre]));
    const sourceCentroCostoNames = new Map(records.centrosCosto.map((center) => [center.id, center.nombre]));
    const sourceProyectoNames = new Map(records.proyectos.map((project) => [project.id, project.nombre]));
    for (const record of records.movimientosDetalle) {
      const { id: sourceId, ...source } = record;
      const sourceHeader = source.cabeceraId == null ? undefined : sourceHeaders.get(source.cabeceraId);
      const sourceCentroCostoId = sourceHeader?.centroCostoId ?? null;
      const sourceProyectoId = sourceHeader?.proyectoId ?? null;
      const data = {
        ...source,
        empresaId: companyId,
        cabeceraId: linkedId(movimientoIds, source.cabeceraId, 'movimiento-detalle.cabeceraId'),
        productoId: linkedId(productoIds, source.productoId, 'movimiento-detalle.productoId'),
        productoNombre: source.productoId == null ? null : sourceProductNames.get(source.productoId) ?? null,
        centroCostoId: linkedId(centroCostoIds, sourceCentroCostoId, 'movimiento-detalle.centroCostoId'),
        centroCostoNombre: sourceCentroCostoId == null ? null : sourceCentroCostoNames.get(sourceCentroCostoId) ?? null,
        proyectoId: linkedId(proyectoIds, sourceProyectoId, 'movimiento-detalle.proyectoId'),
        proyectoNombre: sourceProyectoId == null ? null : sourceProyectoNames.get(sourceProyectoId) ?? null,
      };
      const naturalKey = JSON.stringify([
        data.cabeceraId,
        data.productoId,
        data.cantidad,
        data.precioUnitario,
        data.costoTotal,
      ]);
      let existingRows = existingDetailsByNaturalKey.get(naturalKey);
      if (!existingRows) {
        existingRows = await tx.movimientoDetalle.findMany({
          where: {
            empresaId: companyId,
            cabeceraId: data.cabeceraId,
            productoId: data.productoId,
            cantidad: data.cantidad,
            precioUnitario: data.precioUnitario,
            costoTotal: data.costoTotal,
          },
          select: { id: true },
          orderBy: { id: 'asc' },
        });
        existingDetailsByNaturalKey.set(naturalKey, existingRows);
      }
      const occurrence = detailOccurrencesByNaturalKey.get(naturalKey) ?? 0;
      detailOccurrencesByNaturalKey.set(naturalKey, occurrence + 1);
      const existing = existingRows[occurrence];
      const row = !replaceDatabaseFromBackup && existing
        ? await tx.movimientoDetalle.update({ where: { empresaId_id: { empresaId: companyId, id: existing.id } }, data })
        : await tx.movimientoDetalle.create({ data });
      detalleIds.set(sourceId, row.id);
    }

    for (const record of records.kardex) {
      const { id: _sourceId, ...source } = record;
      const data = {
        ...source,
        empresaId: companyId,
        productoId: linkedId(productoIds, source.productoId, 'kardex.productoId'),
        movimientoDetalleId: linkedId(detalleIds, source.movimientoDetalleId, 'kardex.movimientoDetalleId'),
      };
      const existing = await tx.kardex.findFirst({
        where: {
          empresaId: companyId,
          productoId: data.productoId,
          movimientoDetalleId: data.movimientoDetalleId,
          fecha: data.fecha,
          tipoOperacion: data.tipoOperacion,
          cantidad: data.cantidad,
          costoTotal: data.costoTotal,
        },
        select: { id: true },
      });
      if (!replaceDatabaseFromBackup && existing) {
        await tx.kardex.update({ where: { empresaId_id: { empresaId: companyId, id: existing.id } }, data });
      } else {
        await tx.kardex.create({ data });
      }
    }
  }, { maxWait: 10_000, timeout: 180_000 });

  if (skippedOrphanUserRoles > 0) {
    console.warn(`Se omitieron ${skippedOrphanUserRoles} relaciones usuario-rol huérfanas del respaldo.`);
  }
  console.log('Seed importado desde bakup12nov.sql: datos del respaldo asignados a Palma del Río.');
  console.log('Brighton conserva su propio acceso y empieza sin registros operativos.');
}

seed()
  .catch((error: unknown) => {
    console.error('No se pudo aplicar el seed:', error);
    process.exitCode = 1;
  })
  .finally(async () => prisma.$disconnect());
