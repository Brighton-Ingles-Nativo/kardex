import bcrypt from 'bcryptjs';
import { prisma } from './prisma.js';

const permissions = [
  ['dashboard', 'ver', 'Ver el dashboard'],
  ['productos', 'ver', 'Ver lista de productos'],
  ['productos', 'crear', 'Crear productos'],
  ['productos', 'editar', 'Editar productos'],
  ['productos', 'eliminar', 'Eliminar productos'],
  ['terceros', 'ver', 'Ver directorio'],
  ['terceros', 'crear', 'Crear terceros'],
  ['terceros', 'editar', 'Editar terceros'],
  ['terceros', 'eliminar', 'Eliminar terceros'],
  ['movimientos', 'ver', 'Ver movimientos'],
  ['movimientos', 'crear', 'Crear movimientos'],
  ['movimientos', 'editar', 'Editar movimientos en borrador'],
  ['movimientos', 'eliminar', 'Anular movimientos'],
  ['kardex', 'ver', 'Ver kardex'],
  ['centros_costo', 'ver', 'Ver centros de costo'],
  ['centros_costo', 'crear', 'Crear centros de costo'],
  ['centros_costo', 'editar', 'Editar centros de costo'],
  ['centros_costo', 'eliminar', 'Eliminar centros de costo'],
  ['usuarios', 'ver', 'Ver usuarios del sistema'],
  ['usuarios', 'crear', 'Crear usuarios'],
  ['usuarios', 'editar', 'Editar usuarios'],
  ['usuarios', 'eliminar', 'Desactivar usuarios'],
  ['empresas', 'ver', 'Ver empresas disponibles'],
  ['empresas', 'crear', 'Crear empresas'],
  ['empresas', 'editar', 'Editar empresas'],
  ['empresas', 'eliminar', 'Desactivar empresas'],
  ['roles', 'ver', 'Ver roles'],
  ['roles', 'crear', 'Crear roles'],
  ['roles', 'editar', 'Editar roles y sus permisos'],
  ['roles', 'eliminar', 'Eliminar roles'],
] as const;

const defaultRoles = [
  { nombre: 'SUPER_ADMIN', descripcion: 'Acceso total al sistema', esSistema: true },
  { nombre: 'ALMACENERO', descripcion: 'Gestión de productos, movimientos y terceros', esSistema: false },
  { nombre: 'AUDITOR', descripcion: 'Solo lectura en todos los módulos', esSistema: false },
  { nombre: 'JEFE_ALMACEN', descripcion: 'Almacenero con capacidad de anular movimientos', esSistema: false },
] as const;

function roleHasPermission(roleName: string, modulo: string, accion: string): boolean {
  if (roleName === 'SUPER_ADMIN') return true;
  if (roleName === 'AUDITOR') {
    return ['dashboard', 'productos', 'terceros', 'movimientos', 'kardex', 'centros_costo'].includes(modulo)
      && accion === 'ver';
  }
  if (!['ALMACENERO', 'JEFE_ALMACEN'].includes(roleName)) return false;
  if (!['dashboard', 'productos', 'terceros', 'movimientos', 'kardex', 'centros_costo'].includes(modulo)) return false;
  if (['dashboard', 'kardex'].includes(modulo)) return accion === 'ver';
  if (modulo === 'centros_costo') return ['ver', 'crear', 'editar'].includes(accion);
  return ['ver', 'crear', 'editar'].includes(accion)
    || (roleName === 'JEFE_ALMACEN' && accion === 'eliminar');
}

export async function initAuthTables() {
  await prisma.$transaction(async (tx) => {
    await tx.permiso.createMany({
      data: permissions.map(([modulo, accion, descripcion]) => ({ modulo, accion, descripcion })),
      skipDuplicates: true,
    });

    await Promise.all([
      tx.empresa.upsert({
        where: { codigo: 'PALMA_DEL_RIO' },
        create: { codigo: 'PALMA_DEL_RIO', nombre: 'Palma del Río' },
        update: {},
      }),
      tx.empresa.upsert({
        where: { codigo: 'BRIGHTON' },
        create: { codigo: 'BRIGHTON', nombre: 'Brighton' },
        update: {},
      }),
    ]);
    const companies = await tx.empresa.findMany({ where: { activo: true }, select: { id: true, codigo: true } });

    const existingRoles = await tx.rol.findMany({
      where: { empresaId: { in: companies.map(({ id }) => id) }, nombre: { in: defaultRoles.map(({ nombre }) => nombre) } },
      select: { id: true, empresaId: true, nombre: true },
    });
    const existingRoleKeys = new Set(existingRoles.map((role) => `${role.empresaId}:${role.nombre}`));
    const createdRoleIds = new Set<number>();

    for (const company of companies) {
      for (const role of defaultRoles) {
        if (existingRoleKeys.has(`${company.id}:${role.nombre}`)) continue;
        const createdRole = await tx.rol.create({ data: { ...role, empresaId: company.id } });
        createdRoleIds.add(createdRole.id);
      }
    }

    const [allPermissions, roles] = await Promise.all([
      tx.permiso.findMany({ select: { id: true, modulo: true, accion: true } }),
      tx.rol.findMany({
        where: { empresaId: { in: companies.map(({ id }) => id) }, nombre: { in: defaultRoles.map(({ nombre }) => nombre) } },
        select: { id: true, empresaId: true, nombre: true },
      }),
    ]);
    const rolePermissionPairs = allPermissions.flatMap((permission) =>
      roles
        .filter((role) => createdRoleIds.has(role.id) && roleHasPermission(role.nombre, permission.modulo, permission.accion))
        .map((role) => ({ empresaId: role.empresaId, rolId: role.id, permisoId: permission.id })),
    );
    if (rolePermissionPairs.length) {
      await tx.rolPermiso.createMany({ data: rolePermissionPairs, skipDuplicates: true });
    }

    const adminEmail = 'admin@kardex.com';
    let admin = await tx.usuario.findUnique({ where: { email: adminEmail }, select: { id: true } });
    if (!admin) {
      admin = await tx.usuario.create({
        data: {
          nombre: 'Administrador',
          email: adminEmail,
          passwordHash: await bcrypt.hash('Admin1234!', 10),
        },
        select: { id: true },
      });
    }

    // Keep the bootstrap account recoverable on existing databases too. If it
    // has no active company membership, it cannot sign in to reach company setup.
    const activeMembershipCount = await tx.usuarioEmpresa.count({
      where: { usuarioId: admin.id, activo: true, empresa: { activo: true } },
    });
    if (activeMembershipCount === 0) {
      const initialCompanies = companies.filter(({ codigo }) => ['PALMA_DEL_RIO', 'BRIGHTON'].includes(codigo));
      for (const company of initialCompanies) {
        const superAdminRole = roles.find((role) => role.empresaId === company.id && role.nombre === 'SUPER_ADMIN');
        if (!superAdminRole) continue;
        await tx.usuarioEmpresa.upsert({
          where: { usuarioId_empresaId: { usuarioId: admin.id, empresaId: company.id } },
          create: { usuarioId: admin.id, empresaId: company.id },
          update: { activo: true },
        });
        await tx.usuarioEmpresaRol.upsert({
          where: {
            usuarioId_empresaId_rolId: {
              usuarioId: admin.id,
              empresaId: company.id,
              rolId: superAdminRole.id,
            },
          },
          create: { usuarioId: admin.id, empresaId: company.id, rolId: superAdminRole.id },
          update: {},
        });
      }
    }
  });

  console.log('✅ Permisos y roles inicializados con Prisma');
}
