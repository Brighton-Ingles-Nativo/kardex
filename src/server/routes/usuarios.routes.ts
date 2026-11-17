import { Router, type Response } from 'express';
import bcrypt from 'bcryptjs';
import { prisma } from '../prisma.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';
import { type AuthRequest } from '../middleware/auth.js';
import { checkPermiso } from '../middleware/checkPermiso.js';

const router = Router();

function parseRoleIds(value: unknown): number[] | null {
  if (!Array.isArray(value)) return [];
  const ids = value.map(Number);
  if (ids.some((id) => !Number.isSafeInteger(id) || id <= 0)) return null;
  return [...new Set(ids)];
}

async function listCompanyUsers(empresaId: number) {
  const memberships = await prisma.usuarioEmpresa.findMany({
    where: { empresaId },
    include: {
      usuario: {
        select: { id: true, nombre: true, email: true, activo: true, creadoEn: true, ultimoLogin: true },
      },
      roles: { include: { rol: { select: { id: true, nombre: true } } } },
    },
    orderBy: { usuarioId: 'asc' },
  });

  return toApiShape(memberships.map(({ usuario, roles, activo }) => ({
    ...usuario,
    activo,
    cuentaActiva: usuario.activo,
    roles: roles.map(({ rol }) => rol),
  })));
}

router.get('/', checkPermiso('usuarios', 'ver'), async (req: AuthRequest, res: Response) => {
  try {
    return res.json(await listCompanyUsers(req.empresaId!));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.post('/', checkPermiso('usuarios', 'crear'), async (req: AuthRequest, res: Response) => {
  const { nombre, email, password, roles = [] } = req.body;
  if (!nombre || !email) return res.status(400).json({ error: 'Nombre y email son requeridos' });
  if (password && String(password).length < 6) return res.status(400).json({ error: 'La contraseña debe tener al menos 6 caracteres' });
  const roleIds = parseRoleIds(roles);
  if (!roleIds) return res.status(400).json({ error: 'La lista de roles no es válida' });

  const empresaId = req.empresaId!;
  try {
    const result = await prisma.$transaction(async (tx) => {
      const normalizedEmail = String(email).toLowerCase().trim();
      const validRoles = await tx.rol.findMany({
        where: { empresaId, id: { in: roleIds } },
        select: { id: true },
      });
      if (validRoles.length !== roleIds.length) {
        return { error: 'Uno o más roles no pertenecen a esta empresa', status: 400 as const };
      }

      let user = await tx.usuario.findUnique({ where: { email: normalizedEmail } });
      if (user && !user.activo) {
        return { error: 'La cuenta asociada a este email está desactivada', status: 403 as const };
      }
      if (!user) {
        if (!password || String(password).length < 6) {
          return { error: 'La contraseña debe tener al menos 6 caracteres', status: 400 as const };
        }
        user = await tx.usuario.create({
          data: {
            nombre: String(nombre).trim(),
            email: normalizedEmail,
            passwordHash: await bcrypt.hash(String(password), 10),
          },
        });
      }

      const existingMembership = await tx.usuarioEmpresa.findUnique({
        where: { usuarioId_empresaId: { usuarioId: user.id, empresaId } },
      });
      if (existingMembership?.activo) {
        return { error: 'Este usuario ya pertenece a la empresa', status: 409 as const };
      }

      await tx.usuarioEmpresa.upsert({
        where: { usuarioId_empresaId: { usuarioId: user.id, empresaId } },
        create: { usuarioId: user.id, empresaId, activo: true },
        update: { activo: true },
      });
      await tx.usuarioEmpresaRol.deleteMany({ where: { usuarioId: user.id, empresaId } });
      if (roleIds.length) {
        await tx.usuarioEmpresaRol.createMany({
          data: roleIds.map((rolId) => ({ usuarioId: user.id, empresaId, rolId })),
          skipDuplicates: true,
        });
      }
      return { userId: user.id };
    });

    if ('error' in result) return res.status(result.status).json({ error: result.error });
    const users = await listCompanyUsers(empresaId);
    const user = users.find(({ id }) => id === result.userId);
    return res.json(user);
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'El email ya está registrado' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id', checkPermiso('usuarios', 'editar'), async (req: AuthRequest, res: Response) => {
  const userId = parseId(req.params.id);
  const empresaId = req.empresaId!;
  if (!userId) return res.status(400).json({ error: 'ID de usuario inválido' });
  const { nombre, email, activo, roles } = req.body;
  const roleIds = roles === undefined ? undefined : parseRoleIds(roles);
  if (roleIds === null) return res.status(400).json({ error: 'La lista de roles no es válida' });

  try {
    const result = await prisma.$transaction(async (tx) => {
      const membership = await tx.usuarioEmpresa.findUnique({
        where: { usuarioId_empresaId: { usuarioId: userId, empresaId } },
        include: { roles: { include: { rol: { select: { nombre: true } } } } },
      });
      if (!membership) return { error: 'Usuario no encontrado en esta empresa', status: 404 as const };

      const isSuperAdmin = membership.roles.some(({ rol }) => rol.nombre === 'SUPER_ADMIN');
      if (isSuperAdmin && !req.usuario?.permisos.includes('roles:editar')) {
        return { error: 'No tiene permisos para editar un SUPER_ADMIN', status: 403 as const };
      }

      if (roleIds !== undefined) {
        const validRoles = await tx.rol.findMany({
          where: { empresaId, id: { in: roleIds } },
          select: { id: true },
        });
        if (validRoles.length !== roleIds.length) {
          return { error: 'Uno o más roles no pertenecen a esta empresa', status: 400 as const };
        }
      }

      if (nombre !== undefined || email !== undefined) {
        await tx.usuario.update({
          where: { id: userId },
          data: {
            ...(nombre !== undefined ? { nombre: String(nombre).trim() } : {}),
            ...(email !== undefined ? { email: String(email).toLowerCase().trim() } : {}),
          },
        });
      }
      if (activo !== undefined) {
        await tx.usuarioEmpresa.update({
          where: { usuarioId_empresaId: { usuarioId: userId, empresaId } },
          data: { activo: activo === null ? false : String(activo).toLowerCase() === 'true' },
        });
      }
      if (roleIds !== undefined) {
        await tx.usuarioEmpresaRol.deleteMany({ where: { usuarioId: userId, empresaId } });
        if (roleIds.length) {
          await tx.usuarioEmpresaRol.createMany({
            data: roleIds.map((rolId) => ({ usuarioId: userId, empresaId, rolId })),
            skipDuplicates: true,
          });
        }
      }
      return { userId };
    });

    if ('error' in result) return res.status(result.status).json({ error: result.error });
    const users = await listCompanyUsers(empresaId);
    return res.json(users.find(({ id }) => id === result.userId));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'El email ya está registrado' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id/password', checkPermiso('usuarios', 'editar'), async (req: AuthRequest, res: Response) => {
  const userId = parseId(req.params.id);
  const { password } = req.body;
  if (!userId) return res.status(400).json({ error: 'ID de usuario inválido' });
  if (!password || String(password).length < 6) {
    return res.status(400).json({ error: 'La contraseña debe tener al menos 6 caracteres' });
  }

  try {
    const membership = await prisma.usuarioEmpresa.findUnique({
      where: { usuarioId_empresaId: { usuarioId: userId, empresaId: req.empresaId! } },
    });
    if (!membership) return res.status(404).json({ error: 'Usuario no encontrado en esta empresa' });
    const passwordHash = await bcrypt.hash(String(password), 10);
    await prisma.$transaction([
      prisma.usuario.update({ where: { id: userId }, data: { passwordHash } }),
      prisma.userSession.deleteMany({ where: { usuarioId: userId } }),
      prisma.refreshToken.deleteMany({ where: { usuarioId: userId } }),
    ]);
    return res.json({ success: true });
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.delete('/:id', checkPermiso('usuarios', 'eliminar'), async (req: AuthRequest, res: Response) => {
  const userId = parseId(req.params.id);
  if (!userId) return res.status(400).json({ error: 'ID de usuario inválido' });
  if (userId === req.usuario?.id) return res.status(400).json({ error: 'No puede quitar su propio acceso a la empresa' });

  try {
    const result = await prisma.usuarioEmpresa.updateMany({
      where: { usuarioId: userId, empresaId: req.empresaId! },
      data: { activo: false },
    });
    if (!result.count) return res.status(404).json({ error: 'Usuario no encontrado en esta empresa' });
    return res.json({ success: true });
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

export default router;
