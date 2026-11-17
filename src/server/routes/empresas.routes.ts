import { Router, type Response } from 'express';
import { prisma } from '../prisma.js';
import { isUniqueConstraintError, parseId, toApiShape } from '../orm-utils.js';
import { type AuthRequest } from '../middleware/auth.js';
import { checkPermiso } from '../middleware/checkPermiso.js';

const router = Router();
const standardRoleNames = ['SUPER_ADMIN', 'ALMACENERO', 'AUDITOR', 'JEFE_ALMACEN'];

router.get('/', async (req: AuthRequest, res: Response) => {
  try {
    const memberships = await prisma.usuarioEmpresa.findMany({
      where: { usuarioId: req.usuario!.id, activo: true, empresa: { activo: true } },
      select: { empresa: { select: { id: true, codigo: true, nombre: true, activo: true } } },
      orderBy: { empresaId: 'asc' },
    });
    return res.json(toApiShape(memberships.map(({ empresa }) => empresa)));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.post('/', checkPermiso('empresas', 'crear'), async (req: AuthRequest, res: Response) => {
  const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim() : '';
  const codigo = typeof req.body?.codigo === 'string'
    ? req.body.codigo.trim().toUpperCase().replace(/\s+/g, '_')
    : '';
  if (!nombre) return res.status(400).json({ error: 'El nombre de la empresa es obligatorio' });
  if (!/^[A-Z0-9_-]{2,40}$/.test(codigo)) {
    return res.status(400).json({ error: 'El código debe tener entre 2 y 40 caracteres alfanuméricos' });
  }

  try {
    const company = await prisma.$transaction(async (tx) => {
      const templates = await tx.rol.findMany({
        where: { empresaId: req.empresaId!, nombre: { in: standardRoleNames } },
        include: { rolPermisos: { select: { permisoId: true } } },
      });
      if (templates.length !== standardRoleNames.length) {
        throw new Error('No se encontraron todos los roles base para crear la empresa');
      }

      const createdCompany = await tx.empresa.create({ data: { codigo, nombre } });
      const createdRoles = new Map<string, number>();
      for (const template of templates) {
        const role = await tx.rol.create({
          data: {
            empresaId: createdCompany.id,
            nombre: template.nombre,
            descripcion: template.descripcion,
            esSistema: template.esSistema,
          },
        });
        createdRoles.set(role.nombre, role.id);
        if (template.rolPermisos.length) {
          await tx.rolPermiso.createMany({
            data: template.rolPermisos.map(({ permisoId }) => ({
              empresaId: createdCompany.id,
              rolId: role.id,
              permisoId,
            })),
            skipDuplicates: true,
          });
        }
      }

      await tx.usuarioEmpresa.create({ data: { usuarioId: req.usuario!.id, empresaId: createdCompany.id } });
      const adminRoleId = createdRoles.get('SUPER_ADMIN');
      if (!adminRoleId) throw new Error('No se encontró el rol SUPER_ADMIN para la empresa');
      await tx.usuarioEmpresaRol.create({
        data: { usuarioId: req.usuario!.id, empresaId: createdCompany.id, rolId: adminRoleId },
      });
      return createdCompany;
    });
    return res.status(201).json(toApiShape(company));
  } catch (error) {
    if (isUniqueConstraintError(error)) return res.status(409).json({ error: 'Ya existe una empresa con ese código' });
    return res.status(500).json({ error: String(error) });
  }
});

router.put('/:id', checkPermiso('empresas', 'editar'), async (req: AuthRequest, res: Response) => {
  const empresaId = parseId(req.params.id);
  const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim() : '';
  if (!empresaId || empresaId !== req.empresaId) {
    return res.status(404).json({ error: 'Empresa no encontrada en el contexto actual' });
  }
  if (!nombre) return res.status(400).json({ error: 'El nombre de la empresa es obligatorio' });

  try {
    const company = await prisma.empresa.update({ where: { id: empresaId }, data: { nombre } });
    return res.json(toApiShape(company));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

export default router;
