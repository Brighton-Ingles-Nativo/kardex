import express from 'express';
import { createServer } from 'node:http';
import path from 'path';
import cors from 'cors';
import dotenv from 'dotenv';
import { initAuthTables } from './src/server/initAuth.js';
import authRoutes from './src/server/routes/auth.routes.js';
import empresasRoutes from './src/server/routes/empresas.routes.js';
import usuariosRoutes from './src/server/routes/usuarios.routes.js';
import rolesRoutes from './src/server/routes/roles.routes.js';
import comprobantesRoutes from './src/server/routes/comprobantes.routes.js';
import productosRoutes from './src/server/routes/productos.routes.js';
import tercerosRoutes from './src/server/routes/terceros.routes.js';
import catalogosRoutes from './src/server/routes/catalogos.routes.js';
import centrosCostoRoutes from './src/server/routes/centros-costo.routes.js';
import movimientosRoutes from './src/server/routes/movimientos.routes.js';
import kardexRoutes from './src/server/routes/kardex.routes.js';
import dashboardRoutes from './src/server/routes/dashboard.routes.js';
import { requireEmpresa, verifySession } from './src/server/middleware/auth.js';
import { initializeRealtime } from './src/server/realtime.js';

dotenv.config();

async function startServer() {
  const app = express();
  const port = process.env.PORT ? Number(process.env.PORT) : 3001;
  if (Number.isNaN(port)) throw new Error('PORT inválido');

  const configuredOrigins = (process.env.CORS_ORIGINS || '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
  const allowedOrigins = new Set([
    ...configuredOrigins,
    ...(process.env.NODE_ENV === 'production' ? [] : [
      'http://localhost:5173',
      'http://127.0.0.1:5173',
    ]),
  ]);
  const isAllowedDevelopmentOrigin = (origin: string) => {
    if (process.env.NODE_ENV === 'production') return false;
    try {
      const url = new URL(origin);
      return url.protocol === 'http:' && (url.hostname === 'localhost' || url.hostname === '127.0.0.1');
    } catch {
      return false;
    }
  };

  await initAuthTables();
  app.use(cors({
    origin: (origin, callback) => {
      if (!origin || allowedOrigins.has(origin) || isAllowedDevelopmentOrigin(origin)) return callback(null, true);
      return callback(null, false);
    },
    credentials: true,
  }));
  app.use(express.json());
  app.use('/api/auth', authRoutes);

  app.get('/api/health', (_req, res) => res.json({ status: 'ok', db: 'postgres' }));

  app.use('/api', verifySession, requireEmpresa);
  app.use('/api/empresas', empresasRoutes);
  app.use('/api/usuarios', usuariosRoutes);
  app.use('/api/roles', rolesRoutes);

  app.use('/api', comprobantesRoutes);
  app.use('/api', productosRoutes);
  app.use('/api', tercerosRoutes);
  app.use('/api', catalogosRoutes);
  app.use('/api', centrosCostoRoutes);
  app.use('/api', movimientosRoutes);
  app.use('/api', kardexRoutes);
  app.use('/api', dashboardRoutes);

  const distPath = path.join(process.cwd(), 'dist');
  app.use(express.static(distPath));
  app.get('*', (_req, res) => {
    const indexPath = path.join(distPath, 'index.html');
    res.sendFile(indexPath, (error) => {
      if (error) res.status(404).send('Vite development server is running on port 5173. Go to http://localhost:5173/');
    });
  });

  const httpServer = createServer(app);
  initializeRealtime(httpServer, allowedOrigins, isAllowedDevelopmentOrigin);
  httpServer.listen(port, '0.0.0.0', () => console.log(`Server running on http://localhost:${port}`));
}

startServer().catch((error) => {
  console.error('No se pudo iniciar el backend:', error);
  process.exitCode = 1;
});
