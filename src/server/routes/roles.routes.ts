import { Router, type Response } from 'express';
import { prisma } from '../prisma.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';
import { type AuthRequest } from '../middleware/auth.js';
import { checkPermiso } from '../middleware/checkPermiso.js';

const router = Router();

function parsePermissionIds(value: unknown): number[] | null {
  if (!Array.isArray(value)) return null;
  const ids = value.map(Number);
  if (ids.some((id) => !Number.isSafeInteger(id) || id <= 0)) return null;
  return [...new Set(ids)];
}

router.get('/', checkPermiso('roles', 'ver'), async (req: AuthRequest, res: Response) => {
  try {
    const roles = await prisma.rol.findMany({
      where: { empresaId: req.empresaId! },
      include: { _count: { select: { rolPermisos: true, usuariosEmpresa: true } } },
      orderBy: [{ esSistema: 'desc' }, { nombre: 'asc' }],
    });
    return res.json(toApiShape(roles.map(({ _count, ...role }) => ({
      ...role,
      totalPermisos: String(_count.rolPermisos),
      totalUsuarios: String(_count.usuariosEmpresa),
    }))));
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

router.get('/:id/permisos', checkPermiso('roles', 'ver'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  const empresaId = req.empresaId!;
  try {
    const role = await prisma.rol.findUnique({ where: { empresaId_id: { empresaId, id: rolId } }, select: { id: true } });
    if (!role) return res.status(404).json({ error: 'Rol no encontrado en esta empresa' });
    const permissions = await prisma.permiso.findMany({
      include: { rolPermisos: { where: { empresaId, rolId }, select: { rolId: true } } },
      orderBy: [{ modulo: 'asc' }, { accion: 'asc' }],
    });
    return res.json(toApiShape(permissions.map(({ rolPermisos, ...permission }) => ({
      ...permission,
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
      data: {
        empresaId: req.empresaId!,
        nombre: String(nombre).toUpperCase().trim(),
        descripcion: String(descripcion).trim(),
      },
    });
    return res.json(toApiShape(role));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'Ya existe un rol con ese nombre en esta empresa' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id', checkPermiso('roles', 'editar'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  const empresaId = req.empresaId!;
  const { nombre, descripcion } = req.body;
  try {
    const existing = await prisma.rol.findUnique({ where: { empresaId_id: { empresaId, id: rolId } } });
    if (!existing) return res.status(404).json({ error: 'Rol no encontrado en esta empresa' });
    if (existing.esSistema && nombre && String(nombre).toUpperCase() !== existing.nombre) {
      return res.status(400).json({ error: 'No se puede cambiar el nombre de un rol del sistema' });
    }

    const role = await prisma.rol.update({
      where: { empresaId_id: { empresaId, id: rolId } },
      data: {
        ...(nombre ? { nombre: String(nombre).toUpperCase().trim() } : {}),
        ...(descripcion !== undefined && descripcion !== null ? { descripcion: String(descripcion).trim() } : {}),
      },
    });
    return res.json(toApiShape(role));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(400).json({ error: 'Ya existe un rol con ese nombre en esta empresa' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id/permisos', checkPermiso('roles', 'editar'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  const permisoIds = parsePermissionIds(req.body?.permiso_ids);
  const empresaId = req.empresaId!;
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  if (!permisoIds) return res.status(400).json({ error: 'permiso_ids debe ser una lista de IDs válidos' });

  try {
    const result = await prisma.$transaction(async (tx) => {
      const role = await tx.rol.findUnique({
        where: { empresaId_id: { empresaId, id: rolId } },
        select: { id: true, esSistema: true },
      });
      if (!role) return { error: 'Rol no encontrado en esta empresa', status: 404 as const };
      if (role.esSistema) return { error: 'No se pueden modificar los permisos de un rol del sistema', status: 400 as const };

      const permissions = await tx.permiso.findMany({ where: { id: { in: permisoIds } }, select: { id: true } });
      if (permissions.length !== permisoIds.length) {
        return { error: 'Uno o más permisos no existen', status: 400 as const };
      }

      await tx.rolPermiso.deleteMany({ where: { empresaId, rolId } });
      await tx.rolPermiso.createMany({
        data: permisoIds.map((permisoId) => ({ empresaId, rolId, permisoId })),
        skipDuplicates: true,
      });
      const assigned = await tx.rolPermiso.findMany({
        where: { empresaId, rolId },
        include: { permiso: { select: { id: true, modulo: true, accion: true, descripcion: true } } },
      });
      return { permissions: assigned.map(({ permiso }) => ({ ...permiso, asignado: true })) };
    });
    if ('error' in result) return res.status(result.status).json({ error: result.error });
    return res.json(toApiShape(result.permissions));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.delete('/:id', checkPermiso('roles', 'eliminar'), async (req: AuthRequest, res: Response) => {
  const rolId = parseId(req.params.id);
  const empresaId = req.empresaId!;
  if (!rolId) return res.status(400).json({ error: 'ID de rol inválido' });
  try {
    const existing = await prisma.rol.findUnique({ where: { empresaId_id: { empresaId, id: rolId } } });
    if (!existing) return res.status(404).json({ error: 'Rol no encontrado en esta empresa' });
    if (existing.esSistema) return res.status(400).json({ error: 'No se puede eliminar un rol del sistema' });

    const usersCount = await prisma.usuarioEmpresaRol.count({ where: { empresaId, rolId } });
    if (usersCount > 0) {
      return res.status(400).json({ error: 'No se puede eliminar un rol con usuarios asignados. Reasigne los usuarios primero.' });
    }
    await prisma.rol.delete({ where: { empresaId_id: { empresaId, id: rolId } } });
    return res.json({ success: true });
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

export default router;
