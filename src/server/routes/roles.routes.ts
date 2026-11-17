import { Router, type Response } from 'express';
import { prisma } from '../prisma.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';
import { type AuthRequest, verifySession } from '../middleware/auth.js';
import { checkPermiso } from '../middleware/checkPermiso.js';

const router = Router();
router.use(verifySession);

router.get('/', checkPermiso('roles', 'ver'), async (_req: AuthRequest, res: Response) => {
  try {
    const roles = await prisma.rol.findMany({
      include: { _count: { select: { rolPermisos: true, usuarioRoles: true } } },
      orderBy: [{ esSistema: 'desc' }, { nombre: 'asc' }],
    });
    return res.json(toApiShape(roles.map(({ _count, ...role }) => ({
      ...role,
      totalPermisos: String(_count.rolPermisos),
      totalUsuarios: String(_count.usuarioRoles),
    }))));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.get('/:id/permisos', checkPermiso('roles', 'ver'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  try {
    const permisos = await prisma.permiso.findMany({
      include: { rolPermisos: { where: { rolId }, select: { rolId: true } } },
      orderBy: [{ modulo: 'asc' }, { accion: 'asc' }],
    });
    return res.json(toApiShape(permisos.map(({ rolPermisos, ...permiso }) => ({
      ...permiso,
      asignado: rolPermisos.length > 0,
    }))));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.post('/', checkPermiso('roles', 'crear'), async (req: AuthRequest, res: Response) => {
  const { nombre, descripcion = '' } = req.body;
  if (!nombre) return res.status(400).json({ error: 'El nombre del rol es requerido' });
  try {
    const role = await prisma.rol.create({
      data: { nombre: String(nombre).toUpperCase().trim(), descripcion: String(descripcion).trim() },
    });
    return res.json(toApiShape(role));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'Ya existe un rol con ese nombre' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id', checkPermiso('roles', 'editar'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  const { nombre, descripcion } = req.body;
  try {
    const existing = await prisma.rol.findUnique({ where: { id: rolId } });
    if (!existing) return res.status(404).json({ error: 'Rol no encontrado' });
    if (existing.esSistema && nombre && String(nombre).toUpperCase() !== existing.nombre) {
      return res.status(400).json({ error: 'No se puede cambiar el nombre de un rol del sistema' });
    }

    const role = await prisma.rol.update({
      where: { id: rolId },
      data: {
        ...(nombre ? { nombre: String(nombre).toUpperCase().trim() } : {}),
        ...(descripcion !== undefined && descripcion !== null ? { descripcion: String(descripcion).trim() } : {}),
      },
    });
    return res.json(toApiShape(role));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'Ya existe un rol con ese nombre' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id/permisos', checkPermiso('roles', 'editar'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  const { permiso_ids } = req.body;
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  if (!Array.isArray(permiso_ids)) return res.status(400).json({ error: 'permiso_ids debe ser un array' });

  try {
    const assigned = await prisma.$transaction(async (tx) => {
      const role = await tx.rol.findUnique({ where: { id: rolId }, select: { id: true, esSistema: true } });
      if (!role) return { error: 'Rol no encontrado', status: 404 as const };
      if (role.esSistema) return { error: 'No se pueden modificar los permisos de un rol del sistema', status: 400 as const };

      await tx.rolPermiso.deleteMany({ where: { rolId } });
      await tx.rolPermiso.createMany({
        data: permiso_ids.map((id: unknown) => ({ rolId, permisoId: Number(id) })),
        skipDuplicates: true,
      });
      const permissions = await tx.rolPermiso.findMany({
        where: { rolId },
        include: { permiso: { select: { id: true, modulo: true, accion: true, descripcion: true } } },
      });
      return { permissions: permissions.map(({ permiso }) => ({ ...permiso, asignado: true })) };
    });
    if ('error' in assigned) return res.status(assigned.status).json({ error: assigned.error });
    return res.json(toApiShape(assigned.permissions));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.delete('/:id', checkPermiso('roles', 'eliminar'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  try {
    const existing = await prisma.rol.findUnique({ where: { id: rolId } });
    if (!existing) return res.status(404).json({ error: 'Rol no encontrado' });
    if (existing.esSistema) return res.status(400).json({ error: 'No se puede eliminar un rol del sistema' });

    const usersCount = await prisma.usuarioRol.count({ where: { rolId } });
    if (usersCount > 0) {
      return res.status(400).json({ error: 'No se puede eliminar un rol con usuarios asignados. Reasigne los usuarios primero.' });
    }
    await prisma.rol.delete({ where: { id: rolId } });
    return res.json({ success: true });
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.get('/permisos/all', checkPermiso('roles', 'ver'), async (_req: AuthRequest, res: Response) => {
  try {
    const permissions = await prisma.permiso.findMany({ orderBy: [{ modulo: 'asc' }, { accion: 'asc' }] });
    return res.json(toApiShape(permissions));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

export default router;
