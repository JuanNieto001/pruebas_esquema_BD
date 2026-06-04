USE inventario_ti;

SELECT '--- 1. sql_mode ---' AS chk;
SELECT @@sql_mode;

SELECT '--- 2. tablas sin InnoDB (debe ser vacío) ---' AS chk;
SELECT TABLE_NAME, ENGINE FROM information_schema.TABLES
 WHERE TABLE_SCHEMA='inventario_ti' AND ENGINE<>'InnoDB';

SELECT '--- 3. tablas sin PK (debe ser vacío) ---' AS chk;
SELECT t.TABLE_NAME FROM information_schema.TABLES t
  LEFT JOIN information_schema.TABLE_CONSTRAINTS c
    ON c.TABLE_SCHEMA=t.TABLE_SCHEMA AND c.TABLE_NAME=t.TABLE_NAME AND c.CONSTRAINT_TYPE='PRIMARY KEY'
 WHERE t.TABLE_SCHEMA='inventario_ti' AND t.TABLE_TYPE='BASE TABLE' AND c.CONSTRAINT_NAME IS NULL;

SELECT '--- 4. resumen FKs/CHECKs/Triggers ---' AS chk;
SELECT
 (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='inventario_ti' AND TABLE_TYPE='BASE TABLE') AS tablas,
 (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA='inventario_ti' AND CONSTRAINT_TYPE='FOREIGN KEY') AS fks,
 (SELECT COUNT(*) FROM information_schema.CHECK_CONSTRAINTS WHERE CONSTRAINT_SCHEMA='inventario_ti') AS checks,
 (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='inventario_ti') AS trigs,
 (SELECT COUNT(*) FROM information_schema.VIEWS WHERE TABLE_SCHEMA='inventario_ti') AS vistas,
 (SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='inventario_ti' AND ROUTINE_TYPE='PROCEDURE') AS sps;

SELECT '--- 5. usuarios sin password ---' AS chk;
SELECT User, Host FROM mysql.user WHERE plugin='mysql_native_password' AND authentication_string='';

SELECT '--- 6. privilegios peligrosos en cuentas aplicativas ---' AS chk;
SELECT user, host, Super_priv, File_priv, Process_priv, Create_user_priv, Grant_priv
  FROM mysql.user WHERE User IN ('inventario_app','inventario_ro','inventario_audit');

SELECT '--- 7. charset/collation de la BD ---' AS chk;
SELECT DEFAULT_CHARACTER_SET_NAME, DEFAULT_COLLATION_NAME
  FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='inventario_ti';

SELECT '--- 8. SECURITY_TYPE de SPs ---' AS chk;
SELECT ROUTINE_NAME, SECURITY_TYPE FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='inventario_ti';

SELECT '=== FIN HARDENING ===' AS chk;
