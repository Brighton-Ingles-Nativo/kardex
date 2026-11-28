import 'dotenv/config';
import { spawn } from 'node:child_process';
import net from 'node:net';

const preferredPort = process.env.PORT ? Number(process.env.PORT) : 3001;
if (!Number.isInteger(preferredPort) || preferredPort < 1 || preferredPort > 65535) {
  throw new Error('PORT debe ser un número entre 1 y 65535.');
}

function isPortAvailable(port) {
  return new Promise((resolve, reject) => {
    const probe = net.createServer();
    probe.once('error', (error) => {
      if (error.code === 'EADDRINUSE' || error.code === 'EACCES') return resolve(false);
      reject(error);
    });
    probe.listen({ port, host: '0.0.0.0', exclusive: true }, () => {
      probe.close((error) => error ? reject(error) : resolve(true));
    });
  });
}

async function findAvailablePort(startPort) {
  for (let port = startPort; port <= 65535; port++) {
    if (await isPortAvailable(port)) return port;
  }
  throw new Error(`No se encontró un puerto libre desde ${startPort}.`);
}

const backendPort = await findAvailablePort(preferredPort);
if (backendPort !== preferredPort) {
  console.log(`El puerto ${preferredPort} está ocupado; Kardex usará el ${backendPort}.`);
}

const sharedEnv = {
  ...process.env,
  PORT: String(backendPort),
  VITE_API_PORT: String(backendPort),
};
const npmCommand = process.platform === 'win32' ? 'npm.cmd' : 'npm';
const npmOptions = { stdio: 'inherit', env: sharedEnv, shell: process.platform === 'win32' };
const backend = spawn(npmCommand, ['run', 'dev:backend'], npmOptions);
const frontend = spawn(npmCommand, ['run', 'dev:frontend'], npmOptions);
const children = [backend, frontend];
let stopping = false;

function stop(signal, exitCode = 0) {
  if (stopping) return;
  stopping = true;
  process.exitCode = exitCode;
  for (const child of children) {
    if (child.exitCode === null && child.signalCode === null) child.kill(signal);
  }
}

for (const child of children) {
  child.once('error', (error) => {
    console.error('No se pudo iniciar un proceso de desarrollo:', error);
    stop('SIGTERM', 1);
  });
  child.once('exit', (code, signal) => {
    if (!stopping) stop('SIGTERM', code ?? (signal ? 1 : 0));
  });
}

process.once('SIGINT', () => stop('SIGINT'));
process.once('SIGTERM', () => stop('SIGTERM'));
