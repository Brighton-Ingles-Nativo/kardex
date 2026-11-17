# Prisma y PostgreSQL

`prisma/schema.prisma` modela las 19 tablas, columnas, claves únicas y relaciones encontradas en `bakup12nov.sql`. La migración `prisma/migrations/0001_initial_schema/migration.sql` crea el esquema vacío con esa estructura. El dump conserva los datos; la migración no contiene filas del respaldo.

## Cliente y esquema

- Configura `DATABASE_URL` en `.env` con una conexión PostgreSQL.
- `npm run db:validate` valida el modelo sin conectarse a PostgreSQL.
- `npm run db:generate` genera el cliente en `src/generated/prisma`.
- `npm run db:migrate:deploy` aplica las migraciones a una base vacía.
- `SEED_USER_PASSWORD='tu-clave-local' npm run db:seed` carga registros de muestra del respaldo en la base local `kardex_db`.
- `npm run db:studio` abre Prisma Studio para inspeccionar y editar datos.

El seed toma el registro más reciente disponible de cada tabla y agrega las filas relacionadas que necesita el último movimiento. Es idempotente, resuelve las relaciones por claves únicas y deja que PostgreSQL genere los IDs. Solo acepta `localhost` o `127.0.0.1` con la base `kardex_db`. También crea el usuario de aplicación `admin@kardex.com` con contraseña `Admin1234!` y rol `SUPER_ADMIN`; la contraseña se guarda con hash bcrypt. La contraseña del usuario del respaldo se define desde `SEED_USER_PASSWORD`, sin reutilizar el hash del dump. El refresh token de muestra queda vencido.

El backend usa el cliente compartido en `src/server/prisma.ts`; sus rutas y tareas de inicialización consultan PostgreSQL mediante modelos Prisma. El esquema se crea o actualiza con Prisma antes de iniciar el backend: el servidor ya no crea tablas al arrancar.

## Restaurar el respaldo existente

Si quieres recuperar también los datos de `bakup12nov.sql`, exporta `DATABASE_URL` en la terminal y restaura el dump sobre una base vacía con `psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f bakup12nov.sql`. Después registra `0001_initial_schema` como aplicada con `npx prisma migrate resolve --applied 0001_initial_schema`. No ejecutes `db:migrate:deploy` sobre la base restaurada antes de marcar esa línea base: la migración inicial volvería a crear las tablas.

## Evolucionar el esquema

En desarrollo, modifica primero `prisma/schema.prisma` y crea una migración con `npm run db:migrate:dev -- --name nombre_del_cambio`. En despliegues, aplica las migraciones pendientes con `npm run db:migrate:deploy`.

El esquema refleja los tipos encontrados en el respaldo, incluidos `REAL` para cantidades y costos. Cambiar esos campos a decimales requiere una migración de datos aparte.
