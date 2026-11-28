ALTER TABLE "codigos_producto"
    ADD COLUMN "es_activo" BOOLEAN NOT NULL DEFAULT false;

UPDATE "codigos_producto"
SET "es_activo" = true
WHERE "codigo" = 'ACT';
