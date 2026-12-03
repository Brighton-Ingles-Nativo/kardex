import { Router, type Request, type Response } from 'express';
import bcrypt from 'bcryptjs';
import { prisma } from '../prisma.js';
import { isUniqueConstraintError, toApiShape } from '../orm-utils.js';
import {
  type AuthRequest,
  clearAuthCookies,
  createCsrfToken,
  createSessionToken,
  getSessionCredential,
  hashSessionToken,
  hasValidCsrfToken,
  SESSION_TTL_MS,
  setSessionCookie,
  verifySession,
} from '../middleware/auth.js';
import { disconnectSessionSockets } from '../realtime.js';

const router = Router();
const loginAttempts = new Map<string, { count: number; lastAttempt: number }>();
const MAX_ATTEMPTS = 5;
const BLOCK_DURATION = 15 * 60 * 1000;

function isValidEmail(value: string): boolean {
  return /^[^\s@]+@[^\s@]+$/.test(value);
}

async function getCompanyAccess(usuarioId: number) {
  const memberships = await prisma.usuarioEmpresa.findMany({
    where: { usuarioId, activo: true, empresa: { activo: true } },
    include: {
      empresa: { select: { id: true, codigo: true, nombre: true } },
      roles: {
        include: {
          rol: {
            include: {
              rolPermisos: { include: { permiso: { select: { modulo: true, accion: true } } } },
            },
          },
        },
      },
    },
    orderBy: { empresaId: 'asc' },
  });

  return memberships.map(({ empresa, roles }) => ({
    ...empresa,
    roles: roles.map(({ rol }) => ({ id: rol.id, nombre: rol.nombre, descripcion: rol.descripcion })),
    permisos: [...new Set(roles.flatMap(({ rol }) =>
      rol.rolPermisos.map(({ permiso }) => `${permiso.modulo}:${permiso.accion}`),
    ))],
  }));
}

function userCompanyState(companies: Awaited<ReturnType<typeof getCompanyAccess>>, requestedEmpresaId?: number) {
  const active = companies.find(({ id }) => id === requestedEmpresaId) ?? companies[0];
  return {
    empresas: companies,
    empresaActivaId: active?.id ?? null,
    roles: active?.roles ?? [],
    permisos: active?.permisos ?? [],
  };
}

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
    const empresas = await getCompanyAccess(usuario.id);
    if (empresas.length === 0) {
      return res.status(403).json({ error: 'Tu usuario no tiene acceso a ninguna empresa activa.' });
    }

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
      ...userCompanyState(empresas),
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
          select: { id: true, csrfToken: true },
        });
        if (session && !hasValidCsrfToken(req, session.csrfToken)) {
          return res.status(403).json({ error: 'Token CSRF inválido o ausente', code: 'CSRF_INVALID' });
        }
        if (session) disconnectSessionSockets(session.id);
      } else {
        const session = await prisma.userSession.findUnique({ where: { tokenHash }, select: { id: true } });
        if (session) disconnectSessionSockets(session.id);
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
      },
    });
    if (!usuario) return res.status(404).json({ error: 'Usuario no encontrado' });

    const empresas = await getCompanyAccess(usuario.id);
    if (empresas.length === 0) {
      if (req.sesion) {
        await prisma.userSession.deleteMany({ where: { id: req.sesion.id } });
        if (req.sesion.transport === 'cookie') clearAuthCookies(res);
      }
      return res.status(403).json({
        error: 'Tu usuario no tiene acceso a ninguna empresa activa.',
        code: 'NO_EMPRESA_ACCESS',
      });
    }
    const requestedEmpresaId = Number(req.header('x-empresa-id'));

    return res.json(toApiShape({
      id: usuario.id,
      nombre: usuario.nombre,
      email: usuario.email,
      activo: usuario.activo,
      creadoEn: usuario.creadoEn,
      ultimoLogin: usuario.ultimoLogin,
      ...userCompanyState(empresas, Number.isSafeInteger(requestedEmpresaId) ? requestedEmpresaId : undefined),
    }));
  } catch (error) {
    return res.status(500).json({ error: String(error) });
  }
});

router.patch('/me', verifySession, async (req: AuthRequest, res: Response) => {
  res.setHeader('Cache-Control', 'no-store');
  const nombre = typeof req.body?.nombre === 'string' ? req.body.nombre.trim() : '';
  const email = typeof req.body?.email === 'string' ? req.body.email.trim().toLowerCase() : '';

  if (!nombre || !email) {
    return res.status(400).json({ error: 'Nombre y correo electrónico son requeridos' });
  }
  if (!isValidEmail(email)) {
    return res.status(400).json({ error: 'Ingresa un correo electrónico válido' });
  }

  try {
    const usuario = await prisma.usuario.update({
      where: { id: req.usuario!.id },
      data: { nombre, email },
      select: { id: true, nombre: true, email: true, creadoEn: true, ultimoLogin: true },
    });
    return res.json(toApiShape(usuario));
  } catch (error) {
    if (isUniqueConstraintError(error)) {
      return res.status(409).json({ error: 'Ese correo electrónico ya está registrado' });
    }
    return res.status(500).json({ error: 'No se pudo actualizar el perfil' });
  }
});

router.put('/me/password', verifySession, async (req: AuthRequest, res: Response) => {
  res.setHeader('Cache-Control', 'no-store');
  const currentPassword = req.body?.currentPassword;
  const newPassword = req.body?.newPassword;

  if (typeof currentPassword !== 'string' || !currentPassword) {
    return res.status(400).json({ error: 'Ingresa tu contraseña actual' });
  }
  if (typeof newPassword !== 'string' || newPassword.length < 6) {
    return res.status(400).json({ error: 'La nueva contraseña debe tener al menos 6 caracteres' });
  }
  if (!req.sesion) return res.status(401).json({ error: 'Sesión requerida' });

  try {
    const usuario = await prisma.usuario.findUnique({
      where: { id: req.usuario!.id },
      select: { passwordHash: true },
    });
    if (!usuario) return res.status(404).json({ error: 'Usuario no encontrado' });
    if (!(await bcrypt.compare(currentPassword, usuario.passwordHash))) {
      return res.status(400).json({ error: 'La contraseña actual no es correcta' });
    }

    const passwordHash = await bcrypt.hash(newPassword, 10);
    await prisma.$transaction([
      prisma.usuario.update({ where: { id: req.usuario!.id }, data: { passwordHash } }),
      prisma.userSession.deleteMany({ where: { usuarioId: req.usuario!.id, id: { not: req.sesion.id } } }),
      prisma.refreshToken.deleteMany({ where: { usuarioId: req.usuario!.id } }),
    ]);
    return res.json({ success: true });
  } catch (error) {
    return res.status(500).json({ error: 'No se pudo actualizar la contraseña' });
  }
});

export default router;
