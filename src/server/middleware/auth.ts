import { createHash, randomBytes, timingSafeEqual } from 'node:crypto';
import { type Request, type Response, type NextFunction } from 'express';
import { prisma } from '../prisma.js';

export const SESSION_COOKIE_NAME = 'kardex_session';
export const SESSION_TTL_MS = 30 * 24 * 60 * 60 * 1000;
const SESSION_TOUCH_INTERVAL_MS = 15 * 60 * 1000;

type SessionTransport = 'cookie' | 'bearer';

export interface AuthRequest extends Request {
  usuario?: {
    id: number;
    email: string;
    nombre: string;
    permisos: string[];
  };
  sesion?: {
    id: number;
    tokenHash: string;
    csrfToken: string | null;
    transport: SessionTransport;
  };
}

function getCookie(req: Request, name: string): string | undefined {
  const cookieHeader = req.headers.cookie;
  if (!cookieHeader) return undefined;

  for (const item of cookieHeader.split(';')) {
    const separator = item.indexOf('=');
    if (separator < 0 || item.slice(0, separator).trim() !== name) continue;
    const value = item.slice(separator + 1).trim();
    try {
      return decodeURIComponent(value);
    } catch {
      return value;
    }
  }
  return undefined;
}

function cookieSettings() {
  const configuredSameSite = process.env.AUTH_COOKIE_SAME_SITE?.toLowerCase();
  const sameSite = configuredSameSite === 'strict' || configuredSameSite === 'none'
    ? configuredSameSite
    : 'lax';
  return {
    path: '/',
    sameSite,
    secure: process.env.NODE_ENV === 'production' || sameSite === 'none',
  } as const;
}

export function createSessionToken(): string {
  return randomBytes(32).toString('base64url');
}

export function hashSessionToken(token: string): string {
  return createHash('sha256').update(token).digest('hex');
}

export function createCsrfToken(): string {
  return randomBytes(32).toString('base64url');
}

export function setSessionCookie(res: Response, token: string, maxAge = SESSION_TTL_MS): void {
  res.cookie(SESSION_COOKIE_NAME, token, {
    ...cookieSettings(),
    httpOnly: true,
    maxAge,
  });
}

export function clearAuthCookies(res: Response): void {
  const options = cookieSettings();
  res.clearCookie(SESSION_COOKIE_NAME, { ...options, httpOnly: true });
}

export function getSessionCredential(req: Request): { token: string; transport: SessionTransport } | null {
  const authorization = req.headers.authorization;
  const bearerMatch = authorization?.match(/^Bearer\s+(.+)$/i);
  if (bearerMatch) {
    const token = bearerMatch[1].trim();
    return token ? { token, transport: 'bearer' } : null;
  }

  const cookieToken = getCookie(req, SESSION_COOKIE_NAME);
  return cookieToken ? { token: cookieToken, transport: 'cookie' } : null;
}

export function hasValidCsrfToken(req: Request, expectedToken: string | null | undefined): boolean {
  const headerToken = req.headers['x-csrf-token'];
  if (!expectedToken || typeof headerToken !== 'string' || !/^[A-Za-z0-9_-]{43}$/.test(headerToken)) return false;

  const expectedBuffer = Buffer.from(expectedToken);
  const headerBuffer = Buffer.from(headerToken);
  return expectedBuffer.length === headerBuffer.length && timingSafeEqual(expectedBuffer, headerBuffer);
}

export async function loadUserPermisos(usuarioId: number): Promise<string[]> {
  const roles = await prisma.usuarioRol.findMany({
    where: { usuarioId },
    select: {
      rol: {
        select: {
          rolPermisos: {
            select: { permiso: { select: { modulo: true, accion: true } } },
          },
        },
      },
    },
  });

  return [...new Set(roles.flatMap(({ rol }) =>
    rol.rolPermisos.map(({ permiso }) => `${permiso.modulo}:${permiso.accion}`),
  ))];
}

export const verifySession = async (req: AuthRequest, res: Response, next: NextFunction) => {
  const credential = getSessionCredential(req);
  if (!credential) return res.status(401).json({ error: 'Sesión requerida' });

  try {
    const tokenHash = hashSessionToken(credential.token);
    const session = await prisma.userSession.findUnique({
      where: { tokenHash },
      include: {
        usuario: { select: { id: true, email: true, nombre: true, activo: true } },
      },
    });

    if (!session) return res.status(401).json({ error: 'Sesión inválida' });
    if (session.expiraEn.getTime() <= Date.now() || !session.usuario.activo) {
      await prisma.userSession.deleteMany({ where: { id: session.id } });
      return res.status(401).json({ error: 'Sesión expirada o cuenta desactivada' });
    }

    const safeMethod = req.method === 'GET' || req.method === 'HEAD' || req.method === 'OPTIONS';
    if (credential.transport === 'cookie' && !safeMethod && !hasValidCsrfToken(req, session.csrfToken)) {
      return res.status(403).json({ error: 'Token CSRF inválido o ausente', code: 'CSRF_INVALID' });
    }

    // Keep a 30-day idle window while limiting writes to one per 15 minutes.
    const now = new Date();
    if (now.getTime() - session.ultimoUsoEn.getTime() >= SESSION_TOUCH_INTERVAL_MS) {
      const expiresAt = new Date(now.getTime() + SESSION_TTL_MS);
      const renewed = await prisma.userSession.updateMany({
        where: { id: session.id, expiraEn: { gt: now } },
        data: { expiraEn: expiresAt, ultimoUsoEn: now },
      });
      if (renewed.count === 0) return res.status(401).json({ error: 'Sesión expirada' });
      if (credential.transport === 'cookie') {
        setSessionCookie(res, credential.token);
      }
    }

    req.usuario = {
      id: session.usuario.id,
      email: session.usuario.email,
      nombre: session.usuario.nombre,
      permisos: await loadUserPermisos(session.usuario.id),
    };
    req.sesion = {
      id: session.id,
      tokenHash,
      csrfToken: session.csrfToken,
      transport: credential.transport,
    };
    return next();
  } catch (error: unknown) {
    console.error('Session authentication error:', error);
    return res.status(500).json({ error: 'Error interno del servidor' });
  }
};
