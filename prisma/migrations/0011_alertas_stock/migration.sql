CREATE TABLE "alertas_stock" (
  "id" UUID NOT NULL,
  "empresa_id" INTEGER NOT NULL,
  "producto_id" INTEGER NOT NULL,
  "codigo" TEXT NOT NULL,
  "nombre" TEXT NOT NULL,
  "titulo" TEXT NOT NULL,
  "mensaje" TEXT NOT NULL,
  "probabilidad" REAL NOT NULL,
  "horizonte_dias" INTEGER NOT NULL,
  "activa" BOOLEAN NOT NULL DEFAULT true,
  "creado_en" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "actualizado_en" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "alertas_stock_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "alertas_stock_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "alertas_stock_empresa_id_producto_id_key" ON "alertas_stock"("empresa_id", "producto_id");
CREATE INDEX "alertas_stock_empresa_id_activa_idx" ON "alertas_stock"("empresa_id", "activa");
