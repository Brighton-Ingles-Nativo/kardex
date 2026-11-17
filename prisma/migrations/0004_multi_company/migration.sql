-- Introduce company ownership while preserving the current records under Palma del Río.
-- Brighton starts with no operational records; existing user accounts receive access to both.

CREATE TABLE "empresas" (
    "id" SERIAL NOT NULL,
    "codigo" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "creado_en" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "empresas_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "empresas_codigo_key" ON "empresas"("codigo");

INSERT INTO "empresas" ("codigo", "nombre") VALUES
    ('PALMA_DEL_RIO', 'Palma del Río'),
    ('BRIGHTON', 'Brighton');

-- Every existing domain and configuration row belongs to Palma del Río.
ALTER TABLE "areas" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "centros_costo" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "kardex" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "movimientos_cabecera" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "movimientos_detalle" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "productos" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "proyectos" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "terceros" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "tipos_comprobante" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "tipos_existencia" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "tipos_operacion" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "tipos_tercero" ADD COLUMN "empresa_id" INTEGER;
ALTER TABLE "unidades_medida" ADD COLUMN "empresa_id" INTEGER;

UPDATE "areas" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "centros_costo" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "kardex" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "movimientos_cabecera" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "movimientos_detalle" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "productos" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "proyectos" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "terceros" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "tipos_comprobante" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "tipos_existencia" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "tipos_operacion" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "tipos_tercero" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
UPDATE "unidades_medida" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');

ALTER TABLE "areas" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "centros_costo" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "kardex" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "movimientos_cabecera" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "movimientos_detalle" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "productos" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "proyectos" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "terceros" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "tipos_comprobante" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "tipos_existencia" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "tipos_operacion" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "tipos_tercero" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "unidades_medida" ALTER COLUMN "empresa_id" SET NOT NULL;

-- Roles and role permissions are scoped per company; permission definitions remain global.
ALTER TABLE "roles" ADD COLUMN "empresa_id" INTEGER;
UPDATE "roles" SET "empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');
ALTER TABLE "roles" ALTER COLUMN "empresa_id" SET NOT NULL;
DROP INDEX "roles_nombre_key";

-- Keep the SERIAL sequence ahead of imported role IDs before cloning roles.
SELECT setval(
    pg_get_serial_sequence('roles', 'id'),
    COALESCE((SELECT MAX("id") FROM "roles"), 1),
    EXISTS (SELECT 1 FROM "roles")
);

INSERT INTO "roles" ("empresa_id", "nombre", "descripcion", "es_sistema")
SELECT brighton."id", palma_role."nombre", palma_role."descripcion", palma_role."es_sistema"
FROM "roles" AS palma_role
CROSS JOIN "empresas" AS brighton
WHERE palma_role."empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO')
  AND brighton."codigo" = 'BRIGHTON';

ALTER TABLE "rol_permisos" ADD COLUMN "empresa_id" INTEGER;
UPDATE "rol_permisos" AS rp SET "empresa_id" = r."empresa_id"
FROM "roles" AS r WHERE r."id" = rp."rol_id";

INSERT INTO "rol_permisos" ("empresa_id", "rol_id", "permiso_id")
SELECT brighton."id", brighton_role."id", palma_permission."permiso_id"
FROM "rol_permisos" AS palma_permission
JOIN "roles" AS palma_role ON palma_role."id" = palma_permission."rol_id"
JOIN "empresas" AS brighton ON brighton."codigo" = 'BRIGHTON'
JOIN "roles" AS brighton_role
  ON brighton_role."empresa_id" = brighton."id"
 AND brighton_role."nombre" = palma_role."nombre"
WHERE palma_role."empresa_id" = (SELECT "id" FROM "empresas" WHERE "codigo" = 'PALMA_DEL_RIO');

ALTER TABLE "rol_permisos" DROP CONSTRAINT "rol_permisos_pkey";
ALTER TABLE "rol_permisos" DROP CONSTRAINT "rol_permisos_rol_id_fkey";
ALTER TABLE "rol_permisos" ALTER COLUMN "empresa_id" SET NOT NULL;
ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_pkey" PRIMARY KEY ("empresa_id", "rol_id", "permiso_id");

CREATE TABLE "usuarios_empresas" (
    "usuario_id" INTEGER NOT NULL,
    "empresa_id" INTEGER NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "creado_en" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "usuarios_empresas_pkey" PRIMARY KEY ("usuario_id", "empresa_id")
);

INSERT INTO "usuarios_empresas" ("usuario_id", "empresa_id")
SELECT u."id", e."id" FROM "usuarios" AS u CROSS JOIN "empresas" AS e;

CREATE TABLE "usuario_empresa_roles" (
    "usuario_id" INTEGER NOT NULL,
    "empresa_id" INTEGER NOT NULL,
    "rol_id" INTEGER NOT NULL,
    CONSTRAINT "usuario_empresa_roles_pkey" PRIMARY KEY ("usuario_id", "empresa_id", "rol_id")
);

INSERT INTO "usuario_empresa_roles" ("usuario_id", "empresa_id", "rol_id")
SELECT u."id", e."id", scoped_role."id"
FROM "usuario_roles" AS ur
-- Ignore legacy role links whose user row is missing; they cannot be valid memberships.
JOIN "usuarios" AS u ON u."id" = ur."usuario_id"
JOIN "roles" AS original_role ON original_role."id" = ur."rol_id"
CROSS JOIN "empresas" AS e
JOIN "roles" AS scoped_role
  ON scoped_role."empresa_id" = e."id"
 AND scoped_role."nombre" = original_role."nombre"
WHERE e."codigo" IN ('PALMA_DEL_RIO', 'BRIGHTON');

-- Replace globally unique catalog keys with company-scoped keys.
DROP INDEX "areas_nombre_key";
DROP INDEX "centros_costo_codigo_key";
DROP INDEX "productos_codigo_key";
DROP INDEX "proyectos_nombre_key";
DROP INDEX "terceros_documento_identidad_key";
DROP INDEX "tipos_comprobante_codigo_sunat_key";
DROP INDEX "tipos_comprobante_nombre_key";
DROP INDEX "tipos_existencia_codigo_sunat_key";
DROP INDEX "tipos_operacion_codigo_sunat_key";
DROP INDEX "tipos_tercero_nombre_key";
DROP INDEX "unidades_medida_nombre_key";

CREATE UNIQUE INDEX "areas_empresa_id_nombre_key" ON "areas"("empresa_id", "nombre");
CREATE UNIQUE INDEX "areas_empresa_id_id_key" ON "areas"("empresa_id", "id");
CREATE UNIQUE INDEX "centros_costo_empresa_id_codigo_key" ON "centros_costo"("empresa_id", "codigo");
CREATE UNIQUE INDEX "centros_costo_empresa_id_id_key" ON "centros_costo"("empresa_id", "id");
CREATE UNIQUE INDEX "kardex_empresa_id_id_key" ON "kardex"("empresa_id", "id");
CREATE UNIQUE INDEX "movimientos_cabecera_empresa_id_id_key" ON "movimientos_cabecera"("empresa_id", "id");
CREATE UNIQUE INDEX "movimientos_detalle_empresa_id_id_key" ON "movimientos_detalle"("empresa_id", "id");
CREATE UNIQUE INDEX "productos_empresa_id_codigo_key" ON "productos"("empresa_id", "codigo");
CREATE UNIQUE INDEX "productos_empresa_id_id_key" ON "productos"("empresa_id", "id");
CREATE UNIQUE INDEX "proyectos_empresa_id_nombre_key" ON "proyectos"("empresa_id", "nombre");
CREATE UNIQUE INDEX "proyectos_empresa_id_id_key" ON "proyectos"("empresa_id", "id");
CREATE UNIQUE INDEX "terceros_empresa_id_documento_identidad_key" ON "terceros"("empresa_id", "documento_identidad");
CREATE UNIQUE INDEX "terceros_empresa_id_id_key" ON "terceros"("empresa_id", "id");
CREATE UNIQUE INDEX "tipos_comprobante_empresa_id_codigo_sunat_key" ON "tipos_comprobante"("empresa_id", "codigo_sunat");
CREATE UNIQUE INDEX "tipos_comprobante_empresa_id_nombre_key" ON "tipos_comprobante"("empresa_id", "nombre");
CREATE UNIQUE INDEX "tipos_comprobante_empresa_id_id_key" ON "tipos_comprobante"("empresa_id", "id");
CREATE UNIQUE INDEX "tipos_existencia_empresa_id_codigo_sunat_key" ON "tipos_existencia"("empresa_id", "codigo_sunat");
CREATE UNIQUE INDEX "tipos_existencia_empresa_id_id_key" ON "tipos_existencia"("empresa_id", "id");
CREATE UNIQUE INDEX "tipos_operacion_empresa_id_codigo_sunat_key" ON "tipos_operacion"("empresa_id", "codigo_sunat");
CREATE UNIQUE INDEX "tipos_operacion_empresa_id_id_key" ON "tipos_operacion"("empresa_id", "id");
CREATE UNIQUE INDEX "tipos_tercero_empresa_id_nombre_key" ON "tipos_tercero"("empresa_id", "nombre");
CREATE UNIQUE INDEX "tipos_tercero_empresa_id_id_key" ON "tipos_tercero"("empresa_id", "id");
CREATE UNIQUE INDEX "unidades_medida_empresa_id_nombre_key" ON "unidades_medida"("empresa_id", "nombre");
CREATE UNIQUE INDEX "unidades_medida_empresa_id_id_key" ON "unidades_medida"("empresa_id", "id");
CREATE UNIQUE INDEX "roles_empresa_id_nombre_key" ON "roles"("empresa_id", "nombre");
CREATE UNIQUE INDEX "roles_empresa_id_id_key" ON "roles"("empresa_id", "id");
CREATE INDEX "kardex_empresa_id_producto_id_fecha_idx" ON "kardex"("empresa_id", "producto_id", "fecha");
CREATE INDEX "movimientos_cabecera_empresa_id_fecha_idx" ON "movimientos_cabecera"("empresa_id", "fecha");
CREATE INDEX "movimientos_detalle_empresa_id_cabecera_id_idx" ON "movimientos_detalle"("empresa_id", "cabecera_id");
CREATE INDEX "movimientos_detalle_empresa_id_producto_id_idx" ON "movimientos_detalle"("empresa_id", "producto_id");
CREATE INDEX "usuarios_empresas_empresa_id_idx" ON "usuarios_empresas"("empresa_id");
CREATE INDEX "usuario_empresa_roles_empresa_id_rol_id_idx" ON "usuario_empresa_roles"("empresa_id", "rol_id");

ALTER TABLE "kardex" DROP CONSTRAINT "kardex_producto_id_fkey";
ALTER TABLE "kardex" DROP CONSTRAINT "kardex_movimiento_detalle_id_fkey";
ALTER TABLE "movimientos_cabecera" DROP CONSTRAINT "movimientos_cabecera_tercero_id_fkey";
ALTER TABLE "movimientos_cabecera" DROP CONSTRAINT "movimientos_cabecera_area_id_fkey";
ALTER TABLE "movimientos_cabecera" DROP CONSTRAINT "movimientos_cabecera_proyecto_id_fkey";
ALTER TABLE "movimientos_cabecera" DROP CONSTRAINT "movimientos_cabecera_centro_costo_id_fkey";
ALTER TABLE "movimientos_detalle" DROP CONSTRAINT "movimientos_detalle_cabecera_id_fkey";
ALTER TABLE "movimientos_detalle" DROP CONSTRAINT "movimientos_detalle_producto_id_fkey";

ALTER TABLE "areas" ADD CONSTRAINT "areas_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "centros_costo" ADD CONSTRAINT "centros_costo_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "kardex" ADD CONSTRAINT "kardex_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "movimientos_detalle" ADD CONSTRAINT "movimientos_detalle_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "productos" ADD CONSTRAINT "productos_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "proyectos" ADD CONSTRAINT "proyectos_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "terceros" ADD CONSTRAINT "terceros_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "tipos_comprobante" ADD CONSTRAINT "tipos_comprobante_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "tipos_existencia" ADD CONSTRAINT "tipos_existencia_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "tipos_operacion" ADD CONSTRAINT "tipos_operacion_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "tipos_tercero" ADD CONSTRAINT "tipos_tercero_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "unidades_medida" ADD CONSTRAINT "unidades_medida_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "roles" ADD CONSTRAINT "roles_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "kardex" ADD CONSTRAINT "kardex_producto_empresa_fkey" FOREIGN KEY ("empresa_id", "producto_id") REFERENCES "productos"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "kardex" ADD CONSTRAINT "kardex_detalle_empresa_fkey" FOREIGN KEY ("empresa_id", "movimiento_detalle_id") REFERENCES "movimientos_detalle"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_tercero_empresa_fkey" FOREIGN KEY ("empresa_id", "tercero_id") REFERENCES "terceros"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_area_empresa_fkey" FOREIGN KEY ("empresa_id", "area_id") REFERENCES "areas"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_proyecto_empresa_fkey" FOREIGN KEY ("empresa_id", "proyecto_id") REFERENCES "proyectos"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_centro_costo_empresa_fkey" FOREIGN KEY ("empresa_id", "centro_costo_id") REFERENCES "centros_costo"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "movimientos_detalle" ADD CONSTRAINT "movimientos_detalle_cabecera_empresa_fkey" FOREIGN KEY ("empresa_id", "cabecera_id") REFERENCES "movimientos_cabecera"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "movimientos_detalle" ADD CONSTRAINT "movimientos_detalle_producto_empresa_fkey" FOREIGN KEY ("empresa_id", "producto_id") REFERENCES "productos"("empresa_id", "id") ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "usuarios_empresas" ADD CONSTRAINT "usuarios_empresas_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "usuarios_empresas" ADD CONSTRAINT "usuarios_empresas_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "usuario_empresa_roles" ADD CONSTRAINT "usuario_empresa_roles_membresia_fkey" FOREIGN KEY ("usuario_id", "empresa_id") REFERENCES "usuarios_empresas"("usuario_id", "empresa_id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "usuario_empresa_roles" ADD CONSTRAINT "usuario_empresa_roles_rol_empresa_fkey" FOREIGN KEY ("empresa_id", "rol_id") REFERENCES "roles"("empresa_id", "id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_rol_empresa_fkey" FOREIGN KEY ("empresa_id", "rol_id") REFERENCES "roles"("empresa_id", "id") ON DELETE CASCADE ON UPDATE NO ACTION;

DROP TABLE "usuario_roles";
