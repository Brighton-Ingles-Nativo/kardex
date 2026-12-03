import type { Server as HttpServer } from 'node:http';
import { Server, type Socket } from 'socket.io';
import { prisma } from './prisma.js';
import { hashSessionToken, SESSION_COOKIE_NAME } from './middleware/auth.js';

export type RealtimeResource = 'productos' | 'movimientos';

let io: Server | null = null;

function readCookie(cookieHeader: string | undefined, name: string): string | null {
  if (!cookieHeader) return null;
  for (const part of cookieHeader.split(';')) {
    const separator = part.indexOf('=');
    if (separator < 0 || part.slice(0, separator).trim() !== name) continue;
    const value = part.slice(separator + 1).trim();
    try { return decodeURIComponent(value); } catch { return value; }
  }
  return null;
}

function companyRoom(empresaId: number) { return `empresa:${empresaId}`; }
function sessionRoom(sessionId: number) { return `sesion:${sessionId}`; }

export function initializeRealtime(
  httpServer: HttpServer,
  allowedOrigins: Set<string>,
  allowDevelopmentOrigin: (origin: string) => boolean,
) {
  io = new Server(httpServer, {
    cors: {
      origin: (origin, callback) => {
        if (!origin || allowedOrigins.has(origin) || allowDevelopmentOrigin(origin)) return callback(null, true);
        return callback(new Error('Origen no permitido'));
      },
      credentials: true,
    },
  });

  io.use(async (socket, next) => {
    try {
      const auth = socket.handshake.auth as { token?: unknown; empresaId?: unknown };
      const bearer = typeof auth.token === 'string' ? auth.token.trim() : '';
      const credential = bearer || readCookie(socket.handshake.headers.cookie, SESSION_COOKIE_NAME);
      const empresaId = Number(auth.empresaId);
      if (!credential || !Number.isSafeInteger(empresaId) || empresaId <= 0) {
        return next(new Error('Sesión o empresa requerida'));
      }

      const session = await prisma.userSession.findUnique({
        where: { tokenHash: hashSessionToken(credential) },
        include: { usuario: { select: { id: true, activo: true } } },
      });
      if (!session || session.expiraEn.getTime() <= Date.now() || session.usuario.activo === false) {
        return next(new Error('Sesión inválida o expirada'));
      }

      const membership = await prisma.usuarioEmpresa.findUnique({
        where: { usuarioId_empresaId: { usuarioId: session.usuarioId, empresaId } },
        include: {
          empresa: { select: { activo: true } },
          roles: {
            include: {
              rol: {
                include: { rolPermisos: { include: { permiso: { select: { modulo: true, accion: true } } } } },
              },
            },
          },
        },
      });
      if (!membership?.activo || !membership.empresa.activo) return next(new Error('Sin acceso a la empresa'));

      const roleNames = membership.roles.map(({ rol }) => rol.nombre);
      const permissions = new Set(membership.roles.flatMap(({ rol }) =>
        rol.rolPermisos.map(({ permiso }) => `${permiso.modulo}:${permiso.accion}`),
      ));
      const canReadRealtime = roleNames.includes('SUPER_ADMIN')
        || permissions.has('productos:ver')
        || permissions.has('movimientos:ver')
        || permissions.has('dashboard:ver');
      if (!canReadRealtime) return next(new Error('Sin permiso para recibir actualizaciones'));

      socket.data.sessionId = session.id;
      socket.data.empresaId = empresaId;
      await socket.join([companyRoom(empresaId), sessionRoom(session.id)]);
      return next();
    } catch (error) {
      console.error('Socket.IO authentication error:', error);
      return next(new Error('No se pudo validar la sesión'));
    }
  });

  io.on('connection', (socket: Socket) => {
    // Realtime messages are invalidations only; clients reload through the authenticated REST API.
    socket.onAny((event) => {
      if (event !== 'disconnect') socket.disconnect(true);
    });
  });
  return io;
}

export function emitDataChanged(empresaId: number, resource: RealtimeResource) {
  io?.to(companyRoom(empresaId)).emit('data:changed', { empresaId, resource });
}

export function disconnectSessionSockets(sessionId: number) {
  io?.in(sessionRoom(sessionId)).disconnectSockets(true);
}
