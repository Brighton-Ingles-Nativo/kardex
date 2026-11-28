CREATE TABLE "codigos_producto" (
    "id" SERIAL NOT NULL,
    "empresa_id" INTEGER NOT NULL,
    "codigo" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "descripcion" TEXT,
    "activo" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "codigos_producto_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "codigos_producto_empresa_id_codigo_key"
    ON "codigos_producto"("empresa_id", "codigo");

ALTER TABLE "codigos_producto"
    ADD CONSTRAINT "codigos_producto_empresa_id_fkey"
    FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id")
    ON DELETE RESTRICT ON UPDATE NO ACTION;

INSERT INTO "codigos_producto" ("empresa_id", "codigo", "nombre", "activo")
SELECT empresas."id", inicial."codigo", inicial."nombre", true
FROM "empresas" AS empresas
CROSS JOIN (VALUES
    ('ACT', 'ACTIVOS'),
    ('CON', 'CONSUMIBLES'),
    ('PROY', 'PROYECTOS'),
    ('MKT', 'MARKETING')
) AS inicial("codigo", "nombre")
ON CONFLICT ("empresa_id", "codigo") DO NOTHING;
