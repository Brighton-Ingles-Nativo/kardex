import { Response, NextFunction } from 'express';
import { AuthRequest } from './auth.js';

/**
 * Middleware factory: checks if the authenticated user has a specific permission.
 * Usage: checkPermiso('productos', 'crear')
 */
export const checkPermiso = (modulo: string, accion: string) => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    if (!req.usuario) {
      return res.status(401).json({ error: 'No autenticado' });
    }

    const permisoRequerido = `${modulo}:${accion}`;
    const isSuperAdmin = req.usuario.roles?.some((role) => role.nombre === 'SUPER_ADMIN') ?? false;
    if (!isSuperAdmin && !req.usuario.permisos.includes(permisoRequerido)) {
      return res.status(403).json({ 
        error: `Acceso denegado. Permiso requerido: ${permisoRequerido}`,
        code: 'FORBIDDEN'
      });
    }
    next();
  };
};
