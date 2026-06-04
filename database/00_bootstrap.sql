-- =====================================================================
-- 00_bootstrap.sql — Inventario TI · Inicialización segura
-- =====================================================================
-- Crea la base de datos con charset correcto y tres usuarios separados
-- siguiendo el principio de mínimo privilegio (least privilege).
--
-- Usuarios:
--   * inventario_app    -> CRUD sobre datos (NO DDL, NO GRANT)
--   * inventario_ro     -> Solo lectura (reportes y dashboards)
--   * inventario_audit  -> Solo lectura sobre audit_log
--
-- IMPORTANTE: Cambia TODAS las contraseñas en producción.
-- =====================================================================

-- Asegurar charset y collation a nivel de servidor para esta sesión.
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ---------------------------------------------------------------------
-- 1. Crear la base de datos (si no existe) con charset endurecido.
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS inventario_ti
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE inventario_ti;

-- ---------------------------------------------------------------------
-- 2. Crear usuarios con privilegios mínimos.
--    Las contraseñas DEBEN cambiarse en producción y rotarse cada 90 días.
-- ---------------------------------------------------------------------

-- Usuario de aplicación: CRUD pero NO DDL.
CREATE USER IF NOT EXISTS 'inventario_app'@'%' IDENTIFIED BY 'apppass';
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON inventario_ti.* TO 'inventario_app'@'%';

-- Usuario de solo lectura para reportes/dashboards (Power BI, Metabase, etc.).
CREATE USER IF NOT EXISTS 'inventario_ro'@'%' IDENTIFIED BY 'ropass';
GRANT SELECT ON inventario_ti.* TO 'inventario_ro'@'%';

-- Usuario para auditoría — el GRANT a audit_log se hace al final de schema.sql
-- (cuando la tabla ya existe). Aquí solo se crea el usuario.
CREATE USER IF NOT EXISTS 'inventario_audit'@'%' IDENTIFIED BY 'auditpass';

-- ---------------------------------------------------------------------
-- 3. Revocar privilegios peligrosos que MariaDB pueda haber otorgado
--    por defecto al MARIADB_USER del docker-entrypoint.
-- ---------------------------------------------------------------------
REVOKE ALL PRIVILEGES ON inventario_ti.* FROM 'inventario_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON inventario_ti.* TO 'inventario_app'@'%';

-- Restricciones explícitas: NO GRANT, NO SUPER, NO FILE, NO PROCESS.
-- (No se otorgan; se documenta para claridad.)

FLUSH PRIVILEGES;
