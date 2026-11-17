-- =============================================================================
-- SCRIPT DE LIMPIEZA DE BASE DE DATOS (KARDEX) - VERSIÓN FINAL CORREGIDA
-- =============================================================================
-- Este script elimina la data transaccional y operativa pero MANTIENE:
-- - Usuarios (EXCEPTO el Administrador), Roles y Permisos
-- - Tipos de Terceros y Tipos de Comprobantes
-- - Unidades de Medida y Tipos de Existencia (Configuración de catálogo)
-- =============================================================================

-- IMPORTANTE: Si tuviste un error previo, ejecuta primero: ROLLBACK;
BEGIN;

-- Desactivar temporalmente las restricciones de integridad
SET session_replication_role = 'replica';

-- Limpiar data siguiendo el orden de dependencias en UN SOLO COMANDO
-- Esto evita errores de llaves foráneas.
TRUNCATE TABLE 
    kardex,                 -- Referencia a detalles y productos
    movimientos_detalle,    -- Referencia a cabecera y productos
    movimientos_cabecera,   -- Referencia a maestros y usuarios
    refresh_tokens,         -- Referencia a usuarios
    productos,              -- Maestro
    terceros,               -- Maestro
    centros_costo,          -- Maestro
    areas,                  -- Maestro
    proyectos               -- Maestro
RESTART IDENTITY CASCADE;

-- 3. Eliminar todos los usuarios excepto el administrador principal
-- Esto mantiene el acceso al sistema pero limpia la lista de personal
DELETE FROM usuarios WHERE email != 'admin@kardex.com';

-- Reactivar las restricciones
SET session_replication_role = 'origin';

-- Reiniciar secuencias de IDs para las tablas limpiadas
SELECT setval('kardex_id_seq', 1, false);
SELECT setval('movimientos_detalle_id_seq', 1, false);
SELECT setval('movimientos_cabecera_id_seq', 1, false);
SELECT setval('productos_id_seq', 1, false);
SELECT setval('terceros_id_seq', 1, false);
SELECT setval('centros_costo_id_seq', 1, false);
SELECT setval('areas_id_seq', 1, false);
SELECT setval('proyectos_id_seq', 1, false);
SELECT setval('refresh_tokens_id_seq', 1, false);

-- =============================================================================
-- TABLAS QUE SE MANTIENEN (NO SE TOCAN):
-- usuarios, roles, permisos, rol_permisos, usuario_roles, tipos_tercero, 
-- tipos_comprobante, unidades_medida, tipos_existencia.
-- =============================================================================

COMMIT;

-- Mensaje de confirmación
DO $$
BEGIN
    RAISE NOTICE 'Limpieza completada con éxito. Se mantuvo el administrador y la configuración base.';
END $$;
