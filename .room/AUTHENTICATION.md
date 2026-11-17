# Autenticación de sesiones

La API usa sesiones opacas persistidas en PostgreSQL. El token no contiene datos del usuario; la base de datos guarda su hash SHA-256 y la fecha de expiración. Cada inicio de sesión crea una sesión independiente.

## Navegador

1. Enviar `POST /api/auth/login` con `{ "email": "...", "password": "..." }` y `credentials: 'include'`.
2. La API configura `kardex_session` como cookie `HttpOnly`; la respuesta contiene `usuario`, `expiresAt` y `csrfToken`.
3. Mantener `csrfToken` en memoria y enviarlo en `X-CSRF-Token` en solicitudes que modifican datos. Tras recargar la página, llamar `GET /api/auth/csrf` con `credentials: 'include'` para obtenerlo de nuevo.
4. Enviar `credentials: 'include'` en las solicitudes autenticadas. `POST /api/auth/logout` revoca la sesión y limpia la cookie.

## Aplicación nativa u otro cliente sin cookies

1. Enviar `POST /api/auth/login/token` con las credenciales. La respuesta contiene `sessionToken`, `expiresAt` y `usuario`.
2. Guardar el token en el almacenamiento seguro del sistema operativo y enviarlo como `Authorization: Bearer <sessionToken>`.
3. Para cerrar sesión, enviar `POST /api/auth/logout` con el mismo encabezado. Las solicitudes Bearer no necesitan token CSRF.

Ambos flujos crean el mismo tipo de sesión opaca; el cliente elige cómo transporta su credencial. El token Bearer no es un JWT.

## Duración y revocación

La sesión vence tras 30 días sin actividad autenticada. Una solicitud válida renueva la expiración otros 30 días; para limitar escrituras, el backend registra actividad como máximo una vez cada 15 minutos. Cambiar la contraseña o desactivar la cuenta revoca las sesiones activas del usuario.

Para una SPA y API en orígenes distintos, definir `CORS_ORIGINS` como una lista separada por comas. Si son sitios distintos, configurar HTTPS y `AUTH_COOKIE_SAME_SITE=none`; el valor predeterminado es `lax`.

La base local se sincronizó con `npx prisma db push` y las migraciones `0001`–`0003` quedaron registradas como aplicadas. En una base nueva, aplicar las migraciones con `npm run db:migrate:deploy`. Para una base preexistente creada con `db push` y sin historial de migraciones, sincronizar el esquema y registrar el baseline antes de usar Migrate:

```sh
npx prisma db push
npx prisma migrate resolve --applied 0001_initial_schema
npx prisma migrate resolve --applied 0002_opaque_user_sessions
npx prisma migrate resolve --applied 0003_session_activity_touch
```

Las sesiones anteriores basadas en JWT/refresh tokens no se convierten a sesiones opacas; los usuarios deberán iniciar sesión una vez después del cambio. La tabla histórica `refresh_tokens` se conserva por compatibilidad con la base existente, pero el backend ya no la usa para autenticar.
