-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "areas" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "areas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "centros_costo" (
    "id" SERIAL NOT NULL,
    "codigo" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "descripcion" TEXT,
    "activo" BOOLEAN DEFAULT true,

    CONSTRAINT "centros_costo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kardex" (
    "id" SERIAL NOT NULL,
    "producto_id" INTEGER,
    "movimiento_detalle_id" INTEGER,
    "fecha" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "tipo_operacion" TEXT NOT NULL,
    "cantidad" REAL NOT NULL,
    "costo_unitario" REAL NOT NULL,
    "costo_total" REAL NOT NULL,
    "saldo_cantidad" REAL NOT NULL,
    "saldo_costo_unitario" REAL NOT NULL,
    "saldo_costo_total" REAL NOT NULL,

    CONSTRAINT "kardex_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "movimientos_cabecera" (
    "id" SERIAL NOT NULL,
    "fecha" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "tipo_operacion" TEXT NOT NULL,
    "tipo_comprobante" TEXT,
    "numero_comprobante" TEXT,
    "observaciones" TEXT,
    "tercero_id" INTEGER,
    "estado" TEXT DEFAULT 'CONFIRMADO',
    "moneda" TEXT DEFAULT 'PEN',
    "tipo_cambio" REAL DEFAULT 1.0,
    "serie_comprobante" TEXT,
    "codigo_operacion_sunat" TEXT DEFAULT '02',
    "area_id" INTEGER,
    "proyecto_id" INTEGER,
    "centro_costo_id" INTEGER,
    "documento_pdf" TEXT,
    "usuario_id" INTEGER,

    CONSTRAINT "movimientos_cabecera_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "movimientos_detalle" (
    "id" SERIAL NOT NULL,
    "cabecera_id" INTEGER,
    "producto_id" INTEGER,
    "cantidad" REAL NOT NULL,
    "precio_unitario" REAL DEFAULT 0,
    "porcentaje_descuento" REAL DEFAULT 0,
    "porcentaje_impuesto" REAL DEFAULT 0,
    "costo_unitario" REAL NOT NULL,
    "costo_total" REAL NOT NULL,

    CONSTRAINT "movimientos_detalle_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permisos" (
    "id" SERIAL NOT NULL,
    "modulo" TEXT NOT NULL,
    "accion" TEXT NOT NULL,
    "descripcion" TEXT,

    CONSTRAINT "permisos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "productos" (
    "id" SERIAL NOT NULL,
    "codigo" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "unidad_medida" TEXT NOT NULL,
    "tipo_mercaderia" TEXT NOT NULL,
    "stock_actual" REAL DEFAULT 0,
    "costo_promedio" REAL DEFAULT 0,
    "stock_minimo" REAL DEFAULT 0,
    "codigo_existencia_sunat" TEXT DEFAULT '01',

    CONSTRAINT "productos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "proyectos" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "proyectos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "refresh_tokens" (
    "id" SERIAL NOT NULL,
    "usuario_id" INTEGER,
    "token" TEXT NOT NULL,
    "expira_en" TIMESTAMP(6) NOT NULL,
    "creado_en" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "refresh_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rol_permisos" (
    "rol_id" INTEGER NOT NULL,
    "permiso_id" INTEGER NOT NULL,

    CONSTRAINT "rol_permisos_pkey" PRIMARY KEY ("rol_id","permiso_id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,
    "descripcion" TEXT,
    "es_sistema" BOOLEAN DEFAULT false,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "terceros" (
    "id" SERIAL NOT NULL,
    "tipo_tercero" TEXT NOT NULL,
    "documento_identidad" TEXT NOT NULL,
    "razon_social" TEXT NOT NULL,
    "direccion" TEXT,
    "telefono" TEXT,
    "email" TEXT,
    "tipo_documento_sunat" TEXT DEFAULT '6',

    CONSTRAINT "terceros_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tipos_comprobante" (
    "id" SERIAL NOT NULL,
    "codigo_sunat" TEXT,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "tipos_comprobante_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tipos_existencia" (
    "id" SERIAL NOT NULL,
    "codigo_sunat" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "tipos_existencia_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tipos_operacion" (
    "id" SERIAL NOT NULL,
    "codigo_sunat" TEXT NOT NULL,
    "nombre" TEXT NOT NULL,
    "tipo_movimiento" TEXT NOT NULL,

    CONSTRAINT "tipos_operacion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tipos_tercero" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "tipos_tercero_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "unidades_medida" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "unidades_medida_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "usuario_roles" (
    "usuario_id" INTEGER NOT NULL,
    "rol_id" INTEGER NOT NULL,

    CONSTRAINT "usuario_roles_pkey" PRIMARY KEY ("usuario_id","rol_id")
);

-- CreateTable
CREATE TABLE "usuarios" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "activo" BOOLEAN DEFAULT true,
    "creado_en" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "ultimo_login" TIMESTAMP(6),

    CONSTRAINT "usuarios_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "areas_nombre_key" ON "areas"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "centros_costo_codigo_key" ON "centros_costo"("codigo");

-- CreateIndex
CREATE UNIQUE INDEX "permisos_modulo_accion_key" ON "permisos"("modulo", "accion");

-- CreateIndex
CREATE UNIQUE INDEX "productos_codigo_key" ON "productos"("codigo");

-- CreateIndex
CREATE UNIQUE INDEX "proyectos_nombre_key" ON "proyectos"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "refresh_tokens_token_key" ON "refresh_tokens"("token");

-- CreateIndex
CREATE UNIQUE INDEX "roles_nombre_key" ON "roles"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "terceros_documento_identidad_key" ON "terceros"("documento_identidad");

-- CreateIndex
CREATE UNIQUE INDEX "tipos_comprobante_codigo_sunat_key" ON "tipos_comprobante"("codigo_sunat");

-- CreateIndex
CREATE UNIQUE INDEX "tipos_comprobante_nombre_key" ON "tipos_comprobante"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "tipos_existencia_codigo_sunat_key" ON "tipos_existencia"("codigo_sunat");

-- CreateIndex
CREATE UNIQUE INDEX "tipos_operacion_codigo_sunat_key" ON "tipos_operacion"("codigo_sunat");

-- CreateIndex
CREATE UNIQUE INDEX "tipos_tercero_nombre_key" ON "tipos_tercero"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "unidades_medida_nombre_key" ON "unidades_medida"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "usuarios_email_key" ON "usuarios"("email");

-- AddForeignKey
ALTER TABLE "kardex" ADD CONSTRAINT "kardex_producto_id_fkey" FOREIGN KEY ("producto_id") REFERENCES "productos"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "kardex" ADD CONSTRAINT "kardex_movimiento_detalle_id_fkey" FOREIGN KEY ("movimiento_detalle_id") REFERENCES "movimientos_detalle"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_tercero_id_fkey" FOREIGN KEY ("tercero_id") REFERENCES "terceros"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_area_id_fkey" FOREIGN KEY ("area_id") REFERENCES "areas"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_proyecto_id_fkey" FOREIGN KEY ("proyecto_id") REFERENCES "proyectos"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_centro_costo_id_fkey" FOREIGN KEY ("centro_costo_id") REFERENCES "centros_costo"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "movimientos_cabecera" ADD CONSTRAINT "movimientos_cabecera_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "movimientos_detalle" ADD CONSTRAINT "movimientos_detalle_cabecera_id_fkey" FOREIGN KEY ("cabecera_id") REFERENCES "movimientos_cabecera"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "movimientos_detalle" ADD CONSTRAINT "movimientos_detalle_producto_id_fkey" FOREIGN KEY ("producto_id") REFERENCES "productos"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "refresh_tokens" ADD CONSTRAINT "refresh_tokens_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_rol_id_fkey" FOREIGN KEY ("rol_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_permiso_id_fkey" FOREIGN KEY ("permiso_id") REFERENCES "permisos"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_rol_id_fkey" FOREIGN KEY ("rol_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
