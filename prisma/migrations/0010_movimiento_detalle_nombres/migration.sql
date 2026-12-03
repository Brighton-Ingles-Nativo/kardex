ALTER TABLE "movimientos_detalle"
    ADD COLUMN "producto" TEXT,
    ADD COLUMN "centro_costo" TEXT,
    ADD COLUMN "proyecto" TEXT;

UPDATE "movimientos_detalle" AS detalle
SET "producto" = producto."nombre"
FROM "productos" AS producto
WHERE detalle."empresa_id" = producto."empresa_id"
  AND detalle."producto_id" = producto."id";

UPDATE "movimientos_detalle" AS detalle
SET "centro_costo" = COALESCE(
    (
        SELECT centro."nombre"
        FROM "centros_costo" AS centro
        WHERE centro."empresa_id" = detalle."empresa_id"
          AND centro."id" = detalle."centro_costo_id"
    ),
    (
        SELECT centro."nombre"
        FROM "movimientos_cabecera" AS cabecera
        JOIN "centros_costo" AS centro
          ON centro."empresa_id" = cabecera."empresa_id"
         AND centro."id" = cabecera."centro_costo_id"
        WHERE cabecera."empresa_id" = detalle."empresa_id"
          AND cabecera."id" = detalle."cabecera_id"
    )
)
WHERE detalle."centro_costo_id" IS NOT NULL
   OR EXISTS (
        SELECT 1
        FROM "movimientos_cabecera" AS cabecera
        WHERE cabecera."empresa_id" = detalle."empresa_id"
          AND cabecera."id" = detalle."cabecera_id"
          AND cabecera."centro_costo_id" IS NOT NULL
   );

UPDATE "movimientos_detalle" AS detalle
SET "proyecto" = COALESCE(
    (
        SELECT proyecto."nombre"
        FROM "proyectos" AS proyecto
        WHERE proyecto."empresa_id" = detalle."empresa_id"
          AND proyecto."id" = detalle."proyecto_id"
    ),
    (
        SELECT proyecto."nombre"
        FROM "movimientos_cabecera" AS cabecera
        JOIN "proyectos" AS proyecto
          ON proyecto."empresa_id" = cabecera."empresa_id"
         AND proyecto."id" = cabecera."proyecto_id"
        WHERE cabecera."empresa_id" = detalle."empresa_id"
          AND cabecera."id" = detalle."cabecera_id"
    )
)
WHERE detalle."proyecto_id" IS NOT NULL
   OR EXISTS (
        SELECT 1
        FROM "movimientos_cabecera" AS cabecera
        WHERE cabecera."empresa_id" = detalle."empresa_id"
          AND cabecera."id" = detalle."cabecera_id"
          AND cabecera."proyecto_id" IS NOT NULL
   );
