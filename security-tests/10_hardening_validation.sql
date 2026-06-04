-- =====================================================================
-- 10 · VALIDACIÓN INTEGRAL DE HARDENING
-- =====================================================================
-- OBJETIVO: Lista de comprobaciones finales que verifican que el motor
-- está endurecido y todas las defensas están activas.
-- Ejecutar como inventario_audit (o root para diagnóstico).
-- =====================================================================
USE inventario_ti;

-- 1) SQL_MODE estricto activo
SHOW VARIABLES LIKE 'sql_mode';
-- ESPERADO: incluir STRICT_TRANS_TABLES, NO_ZERO_DATE, NO_ZERO_IN_DATE.

-- 2) Charset/collation correctos
SHOW VARIABLES LIKE 'character_set_server';
SHOW VARIABLES LIKE 'collation_server';
-- ESPERADO: utf8mb4 / utf8mb4_unicode_ci

-- 3) Verificar que NO existen usuarios sin password
SELECT User, Host
  FROM mysql.user
 WHERE authentication_string = '' AND plugin NOT IN ('unix_socket');
-- ESPERADO: 0 filas.

-- 4) Verificar que el usuario aplicativo NO tiene privilegios globales peligrosos
SELECT user, host, Super_priv, File_priv, Process_priv, Create_user_priv, Grant_priv, Reload_priv
  FROM mysql.user
 WHERE User IN ('inventario_app','inventario_ro','inventario_audit');
-- ESPERADO: todos los privilegios listados en 'N'.

-- 5) Tablas sin engine InnoDB (debería ser cero)
SELECT TABLE_NAME, ENGINE
  FROM information_schema.TABLES
 WHERE TABLE_SCHEMA = 'inventario_ti'
   AND ENGINE <> 'InnoDB';
-- ESPERADO: 0 filas.

-- 6) Tablas sin PRIMARY KEY (debería ser cero)
SELECT t.TABLE_NAME
  FROM information_schema.TABLES t
  LEFT JOIN information_schema.TABLE_CONSTRAINTS c
    ON c.TABLE_SCHEMA = t.TABLE_SCHEMA
   AND c.TABLE_NAME   = t.TABLE_NAME
   AND c.CONSTRAINT_TYPE = 'PRIMARY KEY'
 WHERE t.TABLE_SCHEMA = 'inventario_ti'
   AND c.CONSTRAINT_NAME IS NULL;
-- ESPERADO: 0 filas.

-- 7) Foreign keys instaladas (resumen)
SELECT TABLE_NAME, COUNT(*) AS fks
  FROM information_schema.KEY_COLUMN_USAGE
 WHERE TABLE_SCHEMA = 'inventario_ti' AND REFERENCED_TABLE_NAME IS NOT NULL
 GROUP BY TABLE_NAME
 ORDER BY TABLE_NAME;

-- 8) CHECK constraints instaladas (resumen)
SELECT TABLE_NAME, CONSTRAINT_NAME
  FROM information_schema.CHECK_CONSTRAINTS
 WHERE CONSTRAINT_SCHEMA = 'inventario_ti'
 ORDER BY TABLE_NAME;

-- 9) Triggers de auditoría
SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE
  FROM information_schema.TRIGGERS
 WHERE TRIGGER_SCHEMA = 'inventario_ti';

-- 10) Procedures con SECURITY_TYPE
SELECT ROUTINE_NAME, ROUTINE_TYPE, SECURITY_TYPE
  FROM information_schema.ROUTINES
 WHERE ROUTINE_SCHEMA = 'inventario_ti';

-- 11) Vistas con SQL SECURITY
SELECT TABLE_NAME AS VIEW_NAME, SECURITY_TYPE
  FROM information_schema.VIEWS
 WHERE TABLE_SCHEMA = 'inventario_ti';

-- 12) Logs habilitados
SHOW VARIABLES LIKE 'log_bin';
SHOW VARIABLES LIKE 'slow_query_log';
SHOW VARIABLES LIKE 'log_error';

SELECT '10_hardening_validation.sql' AS test_completado;
