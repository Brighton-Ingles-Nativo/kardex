import bcrypt from 'bcrypt';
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

    for (const role of defaultRoles) {
      await tx.rol.upsert({ where: { nombre: role.nombre }, create: role, update: {} });
    }

    const [allPermissions, roles] = await Promise.all([
      tx.permiso.findMany({ select: { id: true, modulo: true, accion: true } }),
      tx.rol.findMany({
        where: { nombre: { in: defaultRoles.map(({ nombre }) => nombre) } },
        select: { id: true, nombre: true },
      }),
    ]);
    const roleIds = new Map(roles.map((role) => [role.nombre, role.id]));
    const rolePermissionPairs = allPermissions.flatMap((permission) =>
      roles
        .filter((role) => roleHasPermission(role.nombre, permission.modulo, permission.accion))
        .map((role) => ({ rolId: role.id, permisoId: permission.id })),
    );
    await tx.rolPermiso.createMany({ data: rolePermissionPairs, skipDuplicates: true });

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
    const superAdminId = roleIds.get('SUPER_ADMIN');
    if (superAdminId) {
      await tx.usuarioRol.createMany({
        data: [{ usuarioId: admin.id, rolId: superAdminId }],
        skipDuplicates: true,
      });
    }
  });

  console.log('✅ Permisos y roles inicializados con Prisma');
}
