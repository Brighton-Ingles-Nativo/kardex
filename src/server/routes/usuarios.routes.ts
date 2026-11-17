import { Router, type Response } from 'express';
import bcrypt from 'bcrypt';
import { prisma } from '../prisma.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';
import { type AuthRequest, verifySession } from '../middleware/auth.js';
import { checkPermiso } from '../middleware/checkPermiso.js';

const router = Router();
router.use(verifySession);

function userResponse<T extends { usuarioRoles: { rol: { id: number; nombre: string } }[] }>(user: T) {
  const { usuarioRoles, ...fields } = user;
  return toApiShape({ ...fields, roles: usuarioRoles.map(({ rol }) => rol) });
}

const userRoleSelection = { usuarioRoles: { select: { rol: { select: { id: true, nombre: true } } } } } as const;

function toBoolean(value: unknown): boolean {
  if (typeof value === 'string') return value.toLowerCase() === 'true';
  return Boolean(value);
}

router.get('/', checkPermiso('usuarios', 'ver'), async (_req: AuthRequest, res: Response) => {
  try {
    const users = await prisma.usuario.findMany({
      select: {
        id: true,
        nombre: true,
        email: true,
        activo: true,
        creadoEn: true,
        ultimoLogin: true,
        ...userRoleSelection,
      },
      orderBy: { id: 'asc' },
    });
    return res.json(users.map((user) => userResponse(user)));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.post('/', checkPermiso('usuarios', 'crear'), async (req: AuthRequest, res: Response) => {
  const { nombre, email, password, roles = [] } = req.body;
  if (!nombre || !email || !password) return res.status(400).json({ error: 'Nombre, email y contraseña son requeridos' });
  if (password.length < 6) return res.status(400).json({ error: 'La contraseña debe tener al menos 6 caracteres' });

  try {
    const passwordHash = await bcrypt.hash(password, 10);
    const user = await prisma.$transaction(async (tx) => {
      const created = await tx.usuario.create({
        data: { nombre: String(nombre).trim(), email: String(email).toLowerCase().trim(), passwordHash },
        select: { id: true, nombre: true, email: true, activo: true, creadoEn: true },
      });
      if (Array.isArray(roles) && roles.length) {
        await tx.usuarioRol.createMany({
          data: roles.map((id: unknown) => ({ usuarioId: created.id, rolId: Number(id) })),
          skipDuplicates: true,
        });
      }
      return tx.usuario.findUniqueOrThrow({
        where: { id: created.id },
        select: {
          id: true,
          nombre: true,
          email: true,
          activo: true,
          creadoEn: true,
          ...userRoleSelection,
        },
      });
    });
    return res.json(userResponse(user));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'El email ya está registrado' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id', checkPermiso('usuarios', 'editar'), async (req: AuthRequest, res: Response) => {
  const userId = parseId(req.params.id);
  if (!userId) return res.status(400).json({ error: 'ID de usuario inválido' });
  const { nombre, email, activo, roles } = req.body;

  try {
    const updated = await prisma.$transaction(async (tx) => {
      const existing = await tx.usuario.findUnique({
        where: { id: userId },
        select: {
          id: true,
          usuarioRoles: { select: { rol: { select: { nombre: true } } } },
        },
      });
      if (!existing) {
        if (Array.isArray(roles) && roles.length) {
          await tx.usuarioRol.createMany({
            data: roles.map((id: unknown) => ({ usuarioId: userId, rolId: Number(id) })),
            skipDuplicates: true,
          });
        }
        return { missing: true as const };
      }
      const isSuperAdmin = existing.usuarioRoles.some(({ rol }) => rol.nombre === 'SUPER_ADMIN');
      if (isSuperAdmin && !req.usuario?.permisos.includes('roles:editar')) {
        return { error: 'No tiene permisos para editar un SUPER_ADMIN', status: 403 as const };
      }

      await tx.usuario.update({
        where: { id: userId },
        data: {
          ...(nombre !== undefined ? { nombre: String(nombre).trim() } : {}),
          ...(email !== undefined ? { email: String(email).toLowerCase().trim() } : {}),
          ...(activo !== undefined ? { activo: activo === null ? null : toBoolean(activo) } : {}),
        },
      });
      if (activo !== undefined && !toBoolean(activo)) {
        await tx.userSession.deleteMany({ where: { usuarioId: userId } });
        await tx.refreshToken.deleteMany({ where: { usuarioId: userId } });
      }
      if (Array.isArray(roles)) {
        await tx.usuarioRol.deleteMany({ where: { usuarioId: userId } });
        if (roles.length) {
          await tx.usuarioRol.createMany({
            data: roles.map((id: unknown) => ({ usuarioId: userId, rolId: Number(id) })),
            skipDuplicates: true,
          });
        }
      }
      const user = await tx.usuario.findUniqueOrThrow({
        where: { id: userId },
        select: {
          id: true,
          nombre: true,
          email: true,
          activo: true,
          creadoEn: true,
          ultimoLogin: true,
          ...userRoleSelection,
        },
      });
      return { user };
    });

    if ('missing' in updated) return res.json({ roles: [] });
    if ('error' in updated) return res.status(updated.status).json({ error: updated.error });
    return res.json(userResponse(updated.user));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'El email ya está registrado' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id/password', checkPermiso('usuarios', 'editar'), async (req: AuthRequest, res: Response) => {
  const userId = parseId(req.params.id);
  const { password } = req.body;
  if (!userId) return res.status(400).json({ error: 'ID de usuario inválido' });
  if (!password || password.length < 6) {
    return res.status(400).json({ error: 'La contraseña debe tener al menos 6 caracteres' });
  }

  try {
    const passwordHash = await bcrypt.hash(password, 10);
    await prisma.$transaction([
      prisma.usuario.updateMany({ where: { id: userId }, data: { passwordHash } }),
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
  if (userId === req.usuario?.id) return res.status(400).json({ error: 'No puede desactivar su propia cuenta' });

  try {
    await prisma.$transaction([
      prisma.usuario.updateMany({ where: { id: userId }, data: { activo: false } }),
      prisma.userSession.deleteMany({ where: { usuarioId: userId } }),
      prisma.refreshToken.deleteMany({ where: { usuarioId: userId } }),
    ]);
    return res.json({ success: true });
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

export default router;
