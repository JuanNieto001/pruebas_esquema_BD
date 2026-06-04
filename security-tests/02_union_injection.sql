-- =====================================================================
-- 02 · UNION-BASED SQL INJECTION
-- =====================================================================
-- OBJETIVO: Demostrar que las consultas parametrizadas son inmunes a UNION
-- y verificar que el usuario aplicativo NO tiene acceso a tablas del sistema.
--
-- PAYLOADS:
--   ' UNION SELECT NULL,version(),NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL --
--   ' UNION SELECT user,password,host,... FROM mysql.user --
--   ' UNION ALL SELECT TABLE_SCHEMA, TABLE_NAME, ... FROM information_schema.tables --
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) PAYLOAD CLÁSICO — extraer versión de MariaDB
-- ---------------------------------------------------------------------
-- Pseudocódigo vulnerable:
--   $sql = "SELECT id_equipo, serial FROM equipos WHERE serial = '$serial'";
-- Atacante: ' UNION SELECT 1, version() --
--
-- Defensa: stored procedure tipado o prepared statement con placeholder ?.
-- Ejemplo de ejecución segura usando PREPARE explícito:
SET @serial_input := 'XYZ-1234';
PREPARE stmt FROM 'SELECT id_equipo, serial FROM equipos WHERE serial = ?';
EXECUTE stmt USING @serial_input;
DEALLOCATE PREPARE stmt;

-- Ahora con un PAYLOAD malicioso: el placeholder lo trata como STRING literal,
-- nunca como SQL ejecutable. El resultado es 0 filas, NO se filtra version().
SET @serial_input := '\' UNION SELECT 1, version() --';
PREPARE stmt FROM 'SELECT id_equipo, serial FROM equipos WHERE serial = ?';
EXECUTE stmt USING @serial_input;
DEALLOCATE PREPARE stmt;

-- ---------------------------------------------------------------------
-- B) INTENTO DE LECTURA DE mysql.user — debe FALLAR por permisos
-- ---------------------------------------------------------------------
-- ESPERADO: ERROR 1142 SELECT command denied
-- SELECT user, password, host FROM mysql.user;

-- ---------------------------------------------------------------------
-- C) INTENTO DE LECTURA DE information_schema (parcialmente accesible)
-- ---------------------------------------------------------------------
-- information_schema es visible pero solo muestra objetos para los que
-- el usuario tiene privilegios. Verificamos que NO ve mysql.*.
SELECT TABLE_SCHEMA, COUNT(*) AS tablas
  FROM information_schema.TABLES
 WHERE TABLE_SCHEMA NOT IN ('information_schema','performance_schema','sys')
 GROUP BY TABLE_SCHEMA;
-- Debe mostrar SOLO 'inventario_ti'. Si aparece 'mysql', hay un fallo de privilegios.

SELECT '02_union_injection.sql' AS test_completado;
