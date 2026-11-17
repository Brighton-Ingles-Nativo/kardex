import { Router, type Request, type Response } from 'express';
import bcrypt from 'bcrypt';
import { prisma } from '../prisma.js';
import { toApiShape } from '../orm-utils.js';
import {
  type AuthRequest,
  clearAuthCookies,
  createCsrfToken,
  createSessionToken,
  getSessionCredential,
  hashSessionToken,
  hasValidCsrfToken,
  loadUserPermisos,
  SESSION_TTL_MS,
  setSessionCookie,
  verifySession,
} from '../middleware/auth.js';

const router = Router();
const loginAttempts = new Map<string, { count: number; lastAttempt: number }>();
const MAX_ATTEMPTS = 5;
const BLOCK_DURATION = 15 * 60 * 1000;

function checkRateLimit(ip: string): boolean {
  const now = Date.now();
  const record = loginAttempts.get(ip);
  if (!record) return true;
  if (now - record.lastAttempt > BLOCK_DURATION) {
    loginAttempts.delete(ip);
    return true;
  }
  return record.count < MAX_ATTEMPTS;
}

function recordAttempt(ip: string) {
  const now = Date.now();
  const record = loginAttempts.get(ip);
  if (!record || now - record.lastAttempt > BLOCK_DURATION) {
    loginAttempts.set(ip, { count: 1, lastAttempt: now });
  } else {
    record.count++;
    record.lastAttempt = now;
  }
}

async function login(req: Request, res: Response, transport: 'cookie' | 'bearer') {
  res.setHeader('Cache-Control', 'no-store');
  const ip = req.ip || req.socket.remoteAddress || 'unknown';
  if (!checkRateLimit(ip)) {
    return res.status(429).json({ error: 'Demasiados intentos. Espere 15 minutos.' });
  }

  const { email, password } = req.body ?? {};
  if (!email || !password) {
    return res.status(400).json({ error: 'Email y contraseña son requeridos' });
  }

  try {
    const usuario = await prisma.usuario.findUnique({
      where: { email: String(email).toLowerCase().trim() },
      select: { id: true, nombre: true, email: true, passwordHash: true, activo: true },
    });
    if (!usuario) {
      recordAttempt(ip);
      return res.status(401).json({ error: 'Credenciales inválidas' });
    }
    if (!usuario.activo) {
      return res.status(403).json({ error: 'Cuenta desactivada. Contacte al administrador.' });
    }
    if (!(await bcrypt.compare(password, usuario.passwordHash))) {
      recordAttempt(ip);
      return res.status(401).json({ error: 'Credenciales inválidas' });
    }

    loginAttempts.delete(ip);
    const sessionToken = createSessionToken();
    const tokenHash = hashSessionToken(sessionToken);
    const csrfToken = transport === 'cookie' ? createCsrfToken() : null;
    const expiresAt = new Date(Date.now() + SESSION_TTL_MS);
    const [roles, permisos] = await Promise.all([
      prisma.usuarioRol.findMany({
        where: { usuarioId: usuario.id },
        select: { rol: { select: { id: true, nombre: true } } },
      }),
      loadUserPermisos(usuario.id),
    ]);

    await prisma.$transaction([
      prisma.userSession.create({
        data: { usuarioId: usuario.id, tokenHash, csrfToken, expiraEn: expiresAt },
      }),
      prisma.userSession.deleteMany({ where: { expiraEn: { lte: new Date() } } }),
      prisma.usuario.update({ where: { id: usuario.id }, data: { ultimoLogin: new Date() } }),
    ]);

    const usuarioResponse = {
      id: usuario.id,
      nombre: usuario.nombre,
      email: usuario.email,
      roles: roles.map(({ rol }) => rol),
      permisos,
    };

    if (transport === 'cookie') {
      setSessionCookie(res, sessionToken);
      return res.json({ usuario: usuarioResponse, expiresAt, csrfToken });
    }

    return res.json({ sessionToken, expiresAt, usuario: usuarioResponse });
  } catch (error) {
    console.error('Login error:', error);
    return res.status(500).json({ error: 'Error interno del servidor' });
  }
}

// Browser login: the session credential is only delivered as an HttpOnly cookie.
router.post('/login', (req: Request, res: Response) => login(req, res, 'cookie'));

// Native/API login: the same opaque credential is returned for Authorization: Bearer.
router.post('/login/token', (req: Request, res: Response) => login(req, res, 'bearer'));

router.get('/csrf', verifySession, (req: AuthRequest, res: Response) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.sesion?.transport !== 'cookie' || !req.sesion.csrfToken) {
    return res.status(400).json({ error: 'La sesión no utiliza cookies' });
  }
  return res.json({ csrfToken: req.sesion.csrfToken });
});

router.post('/logout', async (req: Request, res: Response) => {
  res.setHeader('Cache-Control', 'no-store');
  const credential = getSessionCredential(req);

  try {
    if (credential) {
      const tokenHash = hashSessionToken(credential.token);
      if (credential.transport === 'cookie') {
        const session = await prisma.userSession.findUnique({
          where: { tokenHash },
          select: { csrfToken: true },
        });
        if (session && !hasValidCsrfToken(req, session.csrfToken)) {
          return res.status(403).json({ error: 'Token CSRF inválido o ausente', code: 'CSRF_INVALID' });
        }
      }
      await prisma.userSession.deleteMany({ where: { tokenHash } });
    }
    clearAuthCookies(res);
    return res.json({ success: true });
  } catch (error) {
    console.error('Logout error:', error);
    clearAuthCookies(res);
    return res.status(500).json({ error: 'Error interno del servidor' });
  }
});

router.get('/me', verifySession, async (req: AuthRequest, res: Response) => {
  res.setHeader('Cache-Control', 'no-store');
  try {
    const usuario = await prisma.usuario.findUnique({
      where: { id: req.usuario!.id },
      select: {
        id: true,
        nombre: true,
        email: true,
        activo: true,
        creadoEn: true,
        ultimoLogin: true,
        usuarioRoles: { select: { rol: { select: { id: true, nombre: true, descripcion: true } } } },
      },
    });
    if (!usuario) return res.status(404).json({ error: 'Usuario no encontrado' });

    return res.json(toApiShape({
      id: usuario.id,
      nombre: usuario.nombre,
      email: usuario.email,
      activo: usuario.activo,
      creadoEn: usuario.creadoEn,
      ultimoLogin: usuario.ultimoLogin,
      roles: usuario.usuarioRoles.map(({ rol }) => rol),
      permisos: req.usuario!.permisos,
    }));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

export default router;
