import { Router, type Response } from 'express';
import bcrypt from 'bcryptjs';
import { prisma } from '../prisma.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';
import { type AuthRequest } from '../middleware/auth.js';
import { checkPermiso } from '../middleware/checkPermiso.js';
import type { Prisma } from '../../generated/prisma/client';

const router = Router();

function parseRoleIds(value: unknown): number[] | null {
  if (value === undefined || value === null) return [];
  if (!Array.isArray(value)) return null;
  const ids = value.map(Number);
  if (ids.some((id) => !Number.isSafeInteger(id) || id <= 0)) return null;
  return [...new Set(ids)];
}

function isValidEmail(value: string): boolean {
  return /^[^\s@]+@[^\s@]+$/.test(value);
}

async function getCompanyManagementOptions(tx: Prisma.TransactionClient, actorUserId: number) {
  const memberships = await tx.usuarioEmpresa.findMany({
    where: { usuarioId: actorUserId, activo: true, empresa: { activo: true } },
    select: {
      empresa: { select: { id: true, codigo: true, nombre: true } },
      roles: {
        select: {
          rol: {
            select: {
              nombre: true,
              rolPermisos: {
                select: { permiso: { select: { modulo: true, accion: true } } },
              },
            },
          },
        },
      },
    },
  });

  const options = [];
  for (const membership of memberships) {
    const isSuperAdmin = membership.roles.some(({ rol }) => rol.nombre === 'SUPER_ADMIN');
    const permissions = new Set(membership.roles.flatMap(({ rol }) =>
      rol.rolPermisos.map(({ permiso }) => `${permiso.modulo}:${permiso.accion}`),
    ));
    const canCreate = isSuperAdmin || permissions.has('usuarios:crear');
    const canEdit = isSuperAdmin || permissions.has('usuarios:editar');
    if (!canCreate && !canEdit) continue;

    const roles = await tx.rol.findMany({
      where: { empresaId: membership.empresa.id },
      select: { id: true, nombre: true },
      orderBy: { nombre: 'asc' },
    });
    options.push({
      empresaId: membership.empresa.id,
      empresaCodigo: membership.empresa.codigo,
      empresaNombre: membership.empresa.nombre,
      canCreate,
      canEdit,
      canEditRoles: isSuperAdmin || permissions.has('roles:editar'),
      roles,
    });
  }
  return options;
}

type CompanyAssignmentInput = {
  empresaId: number;
  activo?: boolean;
  roles?: number[];
};

function parseCompanyAssignments(value: unknown, requireActive: boolean): CompanyAssignmentInput[] | null {
  if (!Array.isArray(value)) return null;
  const parsed: CompanyAssignmentInput[] = [];
  const seen = new Set<number>();
  for (const item of value) {
    if (!item || typeof item !== 'object') return null;
    const record = item as Record<string, unknown>;
    const empresaId = Number(record.empresa_id ?? record.empresaId);
    if (!Number.isSafeInteger(empresaId) || empresaId <= 0 || seen.has(empresaId)) return null;
    seen.add(empresaId);
    const roles = record.roles === undefined && !requireActive ? undefined : parseRoleIds(record.roles ?? []);
    if (roles === null) return null;
    const activo = record.activo === undefined ? requireActive : record.activo;
    if (typeof activo !== 'boolean') return null;
    parsed.push({ empresaId, activo, roles });
  }
  return parsed;
}

function sameIds(left: number[], right: number[]): boolean {
  return left.length === right.length && left.every((id) => right.includes(id));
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

router.get('/empresas/opciones', checkPermiso('usuarios', 'ver'), async (req: AuthRequest, res: Response) => {
  try {
    const options = await prisma.$transaction((tx) => getCompanyManagementOptions(tx, req.usuario!.id));
    return res.json(toApiShape(options));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.get('/:id/empresas', checkPermiso('usuarios', 'editar'), async (req: AuthRequest, res: Response) => {
  const userId = parseId(req.params.id);
  if (!userId) return res.status(400).json({ error: 'ID de usuario inválido' });
  try {
    const data = await prisma.$transaction(async (tx) => {
      const user = await tx.usuario.findUnique({ where: { id: userId }, select: { id: true } });
      if (!user) return null;
      const [options, memberships] = await Promise.all([
        getCompanyManagementOptions(tx, req.usuario!.id),
        tx.usuarioEmpresa.findMany({
          where: { usuarioId: userId },
          include: { roles: { select: { rolId: true } } },
        }),
      ]);
      if (!memberships.some(({ empresaId }) => empresaId === req.empresaId)) return null;
      const byCompany = new Map(memberships.map((membership) => [membership.empresaId, membership]));
      return options.map((option) => {
        const membership = byCompany.get(option.empresaId);
        return {
          ...option,
          existe: Boolean(membership),
          activo: membership?.activo ?? false,
          rolesAsignados: membership?.roles.map(({ rolId }) => rolId) ?? [],
        };
      });
    });
    if (!data) return res.status(404).json({ error: 'Usuario no encontrado' });
    return res.json(toApiShape(data));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.post('/', checkPermiso('usuarios', 'crear'), async (req: AuthRequest, res: Response) => {
  const requestBody = req.body ?? {};
  const { nombre, email, password } = requestBody;
  if (typeof nombre !== 'string' || typeof email !== 'string') {
    return res.status(400).json({ error: 'Nombre y email son requeridos' });
  }
  const normalizedName = nombre.trim();
  const normalizedEmail = email.trim().toLowerCase();
  if (!normalizedName || !normalizedEmail) return res.status(400).json({ error: 'Nombre y email son requeridos' });
  if (!isValidEmail(normalizedEmail)) return res.status(400).json({ error: 'Ingresa un email válido' });
  if (password !== undefined && password !== null && typeof password !== 'string') {
    return res.status(400).json({ error: 'La contraseña no es válida' });
  }
  const passwordValue = typeof password === 'string' ? password : '';
  if (passwordValue && passwordValue.length < 6) {
    return res.status(400).json({ error: 'La contraseña debe tener al menos 6 caracteres' });
  }
  const empresaId = req.empresaId!;
  const assignments = requestBody.empresas === undefined
    ? (() => {
      const roleIds = parseRoleIds(req.body.roles ?? []);
      return roleIds ? [{ empresaId, activo: true, roles: roleIds }] : null;
    })()
    : parseCompanyAssignments(requestBody.empresas, true);
  if (!assignments) return res.status(400).json({ error: 'La lista de empresas o roles no es válida' });
  if (!assignments.length || assignments.some(({ activo }) => !activo)) {
    return res.status(400).json({ error: 'Selecciona al menos una empresa para el usuario' });
  }
  if (assignments.some(({ roles }) => !roles?.length)) {
    return res.status(400).json({ error: 'Selecciona al menos un rol para cada empresa' });
  }

  try {
    const result = await prisma.$transaction(async (tx) => {
      const options = await getCompanyManagementOptions(tx, req.usuario!.id);
      const optionsById = new Map(options.map((option) => [option.empresaId, option]));
      for (const assignment of assignments) {
        const option = optionsById.get(assignment.empresaId);
        if (!option?.canCreate) return { error: 'No tiene permiso para agregar usuarios a una de las empresas seleccionadas', status: 403 as const };
        const validRoles = await tx.rol.findMany({
          where: { empresaId: assignment.empresaId, id: { in: assignment.roles ?? [] } },
          select: { id: true, nombre: true },
        });
        if (validRoles.length !== (assignment.roles ?? []).length) {
          return { error: 'Uno o más roles no pertenecen a la empresa seleccionada', status: 400 as const };
        }
        if (validRoles.some(({ nombre: roleName }) => roleName === 'SUPER_ADMIN') && !option.canEditRoles) {
          return { error: 'No tiene permiso para asignar el rol SUPER_ADMIN en una de las empresas seleccionadas', status: 403 as const };
        }
      }

      let user = await tx.usuario.findUnique({ where: { email: normalizedEmail } });
      if (user && !user.activo) {
        return { error: 'La cuenta asociada a este email está desactivada', status: 403 as const };
      }
      if (!user) {
        if (passwordValue.length < 6) {
          return { error: 'La contraseña debe tener al menos 6 caracteres', status: 400 as const };
        }
        user = await tx.usuario.create({
          data: {
            nombre: normalizedName,
            email: normalizedEmail,
            passwordHash: await bcrypt.hash(passwordValue, 10),
          },
        });
      }

      for (const assignment of assignments) {
        const targetEmpresaId = assignment.empresaId;
        const existingMembership = await tx.usuarioEmpresa.findUnique({
          where: { usuarioId_empresaId: { usuarioId: user.id, empresaId: targetEmpresaId } },
        });
        if (existingMembership?.activo) {
          return { error: `Este usuario ya tiene acceso a ${optionsById.get(targetEmpresaId)?.empresaNombre ?? 'la empresa seleccionada'}`, status: 409 as const };
        }
      }
      for (const assignment of assignments) {
        const targetEmpresaId = assignment.empresaId;
        await tx.usuarioEmpresa.upsert({
          where: { usuarioId_empresaId: { usuarioId: user.id, empresaId: targetEmpresaId } },
          create: { usuarioId: user.id, empresaId: targetEmpresaId, activo: true },
          update: { activo: true },
        });
        await tx.usuarioEmpresaRol.deleteMany({ where: { usuarioId: user.id, empresaId: targetEmpresaId } });
        if (assignment.roles?.length) {
          await tx.usuarioEmpresaRol.createMany({
            data: assignment.roles.map((rolId) => ({ usuarioId: user.id, empresaId: targetEmpresaId, rolId })),
            skipDuplicates: true,
          });
        }
      }
      return { userId: user.id };
    });

    if ('error' in result) return res.status(result.status).json({ error: result.error });
    const users = await listCompanyUsers(empresaId);
    const user = users.find(({ id }) => id === result.userId);
    return res.json(user ?? { id: result.userId, nombre: normalizedName, email: normalizedEmail });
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
  const multiCompanyMode = req.body.empresas !== undefined;
  const assignments = multiCompanyMode ? parseCompanyAssignments(req.body.empresas, false) : undefined;
  const roleIds = roles === undefined ? undefined : parseRoleIds(roles);
  if (multiCompanyMode && !assignments) return res.status(400).json({ error: 'La lista de empresas o roles no es válida' });
  if (roleIds === null) return res.status(400).json({ error: 'La lista de roles no es válida' });

  try {
    const result = await prisma.$transaction(async (tx) => {
      if (multiCompanyMode) {
        const user = await tx.usuario.findUnique({ where: { id: userId }, select: { id: true } });
        if (!user) return { error: 'Usuario no encontrado', status: 404 as const };
        const options = await getCompanyManagementOptions(tx, req.usuario!.id);
        const optionsById = new Map(options.map((option) => [option.empresaId, option]));
        const existingMemberships = await tx.usuarioEmpresa.findMany({
          where: { usuarioId: userId, empresa: { activo: true } },
          include: { roles: { include: { rol: { select: { id: true, nombre: true } } } } },
        });
        const existingByCompany = new Map(existingMemberships.map((item) => [item.empresaId, item]));
        if (!existingByCompany.has(empresaId)) {
          return { error: 'Usuario no encontrado en esta empresa', status: 404 as const };
        }

        let resultingActiveMembershipCount = existingMemberships.filter(({ activo }) => activo).length;
        for (const assignment of assignments!) {
          const option = optionsById.get(assignment.empresaId);
          const existing = existingByCompany.get(assignment.empresaId);
          if (!option) return { error: 'No tiene acceso de administración a una de las empresas seleccionadas', status: 403 as const };
          const oldRoleIds = existing?.roles.map(({ rolId }) => rolId) ?? [];
          const roleIdsForCompany = assignment.roles ?? oldRoleIds;
          const roleChanged = !sameIds(oldRoleIds, roleIdsForCompany);
          const membershipChanged = Boolean(existing?.activo) !== assignment.activo;
          const canReactivateWithCreatePermission = Boolean(existing && !existing.activo && assignment.activo && option.canCreate);
          if (existing
            ? (!option.canEdit && (roleChanged || membershipChanged) && !canReactivateWithCreatePermission)
            : assignment.activo && !option.canCreate) {
            return { error: `No tiene permiso para modificar el acceso a ${option.empresaNombre}`, status: 403 as const };
          }
          if (membershipChanged) resultingActiveMembershipCount += assignment.activo ? 1 : -1;
          const isTargetSuperAdmin = existing?.roles.some(({ rol }) => rol.nombre === 'SUPER_ADMIN') ?? false;
          if (isTargetSuperAdmin && !option.canEditRoles && (roleChanged || membershipChanged)) {
            return { error: `No tiene permiso para modificar el acceso de un SUPER_ADMIN en ${option.empresaNombre}`, status: 403 as const };
          }
          const validRoles = await tx.rol.findMany({
            where: { empresaId: assignment.empresaId, id: { in: roleIdsForCompany } },
            select: { id: true, nombre: true },
          });
          if (validRoles.length !== roleIdsForCompany.length) {
            return { error: `Uno o más roles no pertenecen a ${option.empresaNombre}`, status: 400 as const };
          }
          if (validRoles.some(({ id: roleId, nombre: roleName }) => roleName === 'SUPER_ADMIN' && !oldRoleIds.includes(roleId)) && !option.canEditRoles) {
            return { error: `No tiene permiso para asignar SUPER_ADMIN en ${option.empresaNombre}`, status: 403 as const };
          }
        }
        if (!resultingActiveMembershipCount) {
          return { error: 'El usuario debe conservar acceso a al menos una empresa', status: 400 as const };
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
        for (const assignment of assignments!) {
          const existing = existingByCompany.get(assignment.empresaId);
          if (!existing && assignment.activo) {
            await tx.usuarioEmpresa.create({
              data: { usuarioId: userId, empresaId: assignment.empresaId, activo: true },
            });
          } else if (existing && existing.activo !== assignment.activo) {
            await tx.usuarioEmpresa.update({
              where: { usuarioId_empresaId: { usuarioId: userId, empresaId: assignment.empresaId } },
              data: { activo: assignment.activo },
            });
          }
          const oldRoleIds = existing?.roles.map(({ rolId }) => rolId) ?? [];
          if (assignment.roles !== undefined && !sameIds(assignment.roles, oldRoleIds)) {
            await tx.usuarioEmpresaRol.deleteMany({ where: { usuarioId: userId, empresaId: assignment.empresaId } });
            if (assignment.roles.length) {
              await tx.usuarioEmpresaRol.createMany({
                data: assignment.roles.map((rolId) => ({ usuarioId: userId, empresaId: assignment.empresaId, rolId })),
                skipDuplicates: true,
              });
            }
          }
        }
        return { userId };
      }

      const membership = await tx.usuarioEmpresa.findUnique({
        where: { usuarioId_empresaId: { usuarioId: userId, empresaId } },
        include: { roles: { include: { rol: { select: { nombre: true } } } } },
      });
      if (!membership) return { error: 'Usuario no encontrado en esta empresa', status: 404 as const };

      const isSuperAdmin = membership.roles.some(({ rol }) => rol.nombre === 'SUPER_ADMIN');
      const canEditRoles = req.usuario?.roles?.some(({ nombre: roleName }) => roleName === 'SUPER_ADMIN')
        || req.usuario?.permisos.includes('roles:editar');
      if (isSuperAdmin && !canEditRoles) {
        return { error: 'No tiene permisos para editar un SUPER_ADMIN', status: 403 as const };
      }

      if (activo !== undefined && String(activo).toLowerCase() !== 'true' && membership.activo) {
        const activeMembershipCount = await tx.usuarioEmpresa.count({ where: { usuarioId: userId, activo: true, empresa: { activo: true } } });
        if (activeMembershipCount <= 1) {
          return { error: 'El usuario debe conservar acceso a al menos una empresa', status: 400 as const };
        }
      }

      if (roleIds !== undefined) {
        const validRoles = await tx.rol.findMany({
          where: { empresaId, id: { in: roleIds } },
          select: { id: true, nombre: true },
        });
        if (validRoles.length !== roleIds.length) {
          return { error: 'Uno o más roles no pertenecen a esta empresa', status: 400 as const };
        }
        if (validRoles.some(({ nombre: roleName }) => roleName === 'SUPER_ADMIN') && !canEditRoles) {
          return { error: 'No tiene permiso para asignar el rol SUPER_ADMIN', status: 403 as const };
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
    const membership = await prisma.usuarioEmpresa.findUnique({
      where: { usuarioId_empresaId: { usuarioId: userId, empresaId: req.empresaId! } },
    });
    if (!membership) return res.status(404).json({ error: 'Usuario no encontrado en esta empresa' });
    if (membership.activo) {
      const activeMembershipCount = await prisma.usuarioEmpresa.count({
        where: { usuarioId: userId, activo: true, empresa: { activo: true } },
      });
      if (activeMembershipCount <= 1) return res.status(400).json({ error: 'El usuario debe conservar acceso a al menos una empresa' });
    }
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
