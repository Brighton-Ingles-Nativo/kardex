import type { Server as HttpServer } from 'node:http';
import { Server, type Socket } from 'socket.io';
import { prisma } from './prisma.js';
import { hashSessionToken, renewSessionActivity, SESSION_COOKIE_NAME, SESSION_TOUCH_INTERVAL_MS } from './middleware/auth.js';
import { listStockAlerts, queueStockAlertEvaluation, startStockAlerts } from './services/stock-alerts.service.js';

export type RealtimeResource = 'productos' | 'movimientos' | 'alertas-stock';

let io: Server | null = null;

function connectionError(message: string, code = 'AUTH_INVALID') {
  return Object.assign(new Error(message), { data: { code } });
}

async function hasCurrentAccess(socket: Pick<Socket, 'data'>, resource: RealtimeResource): Promise<boolean> {
  const session = await prisma.userSession.findUnique({
    where: { id: socket.data.sessionId },
    include: { usuario: { select: { activo: true } } },
  });
  if (!session || !session.usuario.activo || session.expiraEn.getTime() <= Date.now()) return false;
  const membership = await prisma.usuarioEmpresa.findUnique({
    where: { usuarioId_empresaId: { usuarioId: session.usuarioId, empresaId: socket.data.empresaId } },
    include: {
      empresa: { select: { activo: true } },
      roles: { include: { rol: { include: { rolPermisos: { include: { permiso: true } } } } } },
    },
  });
  if (!membership?.activo || !membership.empresa.activo) return false;
  const admin = membership.roles.some(({ rol }) => rol.nombre === 'SUPER_ADMIN');
  const permissions = membership.roles.flatMap(({ rol }) => rol.rolPermisos.map(({ permiso }) => `${permiso.modulo}:${permiso.accion}`));
  const allowed = admin || (resource === 'alertas-stock'
    ? permissions.includes('productos:ver')
    : permissions.includes(`${resource}:ver`) || permissions.includes('dashboard:ver'));
  return allowed && Boolean(await renewSessionActivity(session));
}

async function publishToResource(empresaId: number, resource: RealtimeResource, event: string, payload: unknown) {
  const sockets = await io?.in(resourceRoom(empresaId, resource)).fetchSockets();
  for (const socket of sockets ?? []) {
    try {
      if (await hasCurrentAccess(socket, resource)) socket.emit(event, payload);
      else socket.disconnect(true);
    } catch (error) { console.error('No se pudo validar el destinatario del evento:', error); }
  }
}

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

function resourceRoom(empresaId: number, resource: RealtimeResource) { return `empresa:${empresaId}:${resource}`; }
function sessionRoom(sessionId: number) { return `sesion:${sessionId}`; }

export function initializeRealtime(
  httpServer: HttpServer,
  allowedOrigins: Set<string>,
  allowDevelopmentOrigin: (origin: string) => boolean,
) {
  io = new Server(httpServer, {
    transports: ['websocket'],
    allowRequest: (request, callback) => {
      const origin = request.headers.origin;
      const host = String(request.headers['x-forwarded-host'] ?? request.headers.host ?? '').split(',')[0].trim();
      let sameHost = false;
      try { sameHost = typeof origin === 'string' && new URL(origin).host === host; } catch { /* Invalid origins are rejected. */ }
      callback(null, !origin || sameHost || allowedOrigins.has(origin) || allowDevelopmentOrigin(origin));
    },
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
        return next(connectionError('Sesión o empresa requerida'));
      }

      const session = await prisma.userSession.findUnique({
        where: { tokenHash: hashSessionToken(credential) },
        include: { usuario: { select: { id: true, activo: true } } },
      });
      if (!session || session.expiraEn.getTime() <= Date.now() || !session.usuario.activo) {
        return next(connectionError('Sesión inválida o expirada'));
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
      if (!membership?.activo || !membership.empresa.activo) return next(connectionError('Sin acceso a la empresa'));

      const roleNames = membership.roles.map(({ rol }) => rol.nombre);
      const permissions = new Set(membership.roles.flatMap(({ rol }) =>
        rol.rolPermisos.map(({ permiso }) => `${permiso.modulo}:${permiso.accion}`),
      ));
      const isSuperAdmin = roleNames.includes('SUPER_ADMIN');
      const canReadDashboard = isSuperAdmin || permissions.has('dashboard:ver');
      const allowedResources: RealtimeResource[] = [];
      if (isSuperAdmin || canReadDashboard || permissions.has('productos:ver')) allowedResources.push('productos');
      if (isSuperAdmin || canReadDashboard || permissions.has('movimientos:ver')) allowedResources.push('movimientos');
      if (isSuperAdmin || permissions.has('productos:ver')) allowedResources.push('alertas-stock');
      if (allowedResources.length === 0) return next(connectionError('Sin permiso para recibir actualizaciones'));
      if (!await renewSessionActivity(session)) return next(connectionError('Sesión inválida o expirada'));

      socket.data.sessionId = session.id;
      socket.data.empresaId = empresaId;
      socket.data.allowedResources = allowedResources;
      socket.data.usuarioId = session.usuarioId;
      await socket.join(sessionRoom(session.id));
      return next();
    } catch (error) {
      console.error('Socket.IO authentication error:', error);
      return next(connectionError('No se pudo validar la sesión', 'RETRY_LATER'));
    }
  });

  io.on('connection', (socket: Socket) => {
    let lastActivityCheck = Date.now();
    const onPacket = (packet: { type: string }) => {
      if (packet.type !== 'pong' || Date.now() - lastActivityCheck < SESSION_TOUCH_INTERVAL_MS) return;
      lastActivityCheck = Date.now();
      // Reuse the existing WebSocket heartbeat; no polling or additional client requests.
      void (async () => {
        const session = await prisma.userSession.findUnique({
          where: { id: socket.data.sessionId },
          include: { usuario: { select: { activo: true } } },
        });
        if (!session || !session.usuario.activo || !await renewSessionActivity(session)) socket.disconnect(true);
      })().catch((error) => console.error('No se pudo renovar la sesión del socket:', error));
    };
    socket.conn.on('packet', onPacket);
    socket.once('disconnect', () => socket.conn.off('packet', onPacket));
    socket.on('realtime:subscribe', async (
      requested: unknown,
      acknowledge?: (response: { ok: boolean; resources?: RealtimeResource[]; error?: string }) => void,
    ) => {
      if (typeof acknowledge !== 'function') return;
      if (!Array.isArray(requested) || requested.length > 3 || requested.some((item) => !['productos', 'movimientos', 'alertas-stock'].includes(item))) {
        acknowledge({ ok: false, error: 'Lista de suscripciones inválida' });
        return;
      }
      const resources = [...new Set(requested as RealtimeResource[])];
      const allowed = socket.data.allowedResources as RealtimeResource[];
      if (resources.some((resource) => !allowed.includes(resource))) {
        acknowledge({ ok: false, error: 'No tienes permiso para esa suscripción' });
        return;
      }
      const empresaId = socket.data.empresaId as number;
      try {
        for (const resource of resources) {
          if (!await hasCurrentAccess(socket, resource)) {
            acknowledge({ ok: false, error: 'La sesión o los permisos ya no son válidos.' });
            socket.disconnect(true);
            return;
          }
        }
        await socket.join(resources.map((resource) => resourceRoom(empresaId, resource)));
        acknowledge({ ok: true, resources });
        if (resources.includes('alertas-stock')) {
          const alerts = await listStockAlerts(empresaId);
          if (socket.connected) socket.emit('stock:alerts', { empresaId, alerts });
          queueStockAlertEvaluation(empresaId);
        }
      } catch (error) {
        console.error('No se pudo completar la suscripción:', error);
        socket.emit('realtime:error', { message: 'No se pudieron cargar las alertas de stock.' });
      }
    });

    // The client may subscribe; all other client events are rejected.
    socket.onAny((event) => {
      if (event !== 'realtime:subscribe') socket.disconnect(true);
    });
  });
  startStockAlerts((empresaId, alerts) => {
    void publishToResource(empresaId, 'alertas-stock', 'stock:alerts', { empresaId, alerts });
  });
  return io;
}

export function emitDataChanged(empresaId: number, resource: RealtimeResource) {
  void publishToResource(empresaId, resource, 'data:changed', { empresaId, resource });
  if (resource === 'productos') queueStockAlertEvaluation(empresaId);
}

export function disconnectSessionSockets(sessionId: number) {
  io?.in(sessionRoom(sessionId)).disconnectSockets(true);
}
