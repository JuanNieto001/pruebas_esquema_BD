-- =====================================================================
-- 04 · TIME-BASED BLIND SQL INJECTION
-- =====================================================================
-- OBJETIVO: Verificar que SLEEP() / BENCHMARK() inyectados se convierten
-- en cadenas literales y NO se ejecutan como funciones SQL.
--
-- PAYLOADS típicos:
--   ' OR SLEEP(5) --
--   ' OR IF(SUBSTRING(@@version,1,1)='1', SLEEP(5), 0) --
--   '; SELECT BENCHMARK(5000000, MD5('a')) --
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) DEMOSTRACIÓN ÚTIL: medir tiempo de una consulta segura
-- ---------------------------------------------------------------------
SET @t_inicio := NOW(6);
SET @cedula := '12345678';
PREPARE stmt FROM 'SELECT id_usuario FROM usuarios WHERE cedula_usuario = ? AND deleted_at IS NULL';
EXECUTE stmt USING @cedula;
DEALLOCATE PREPARE stmt;
SELECT TIMESTAMPDIFF(MICROSECOND, @t_inicio, NOW(6)) AS micros_query_segura;

-- ---------------------------------------------------------------------
-- B) PAYLOAD inyectado vía parámetro tipado — DEBE seguir siendo rápido
-- ---------------------------------------------------------------------
SET @t_inicio := NOW(6);
SET @cedula := '12345\' OR SLEEP(5) --';  -- payload time-based
PREPARE stmt FROM 'SELECT id_usuario FROM usuarios WHERE cedula_usuario = ? AND deleted_at IS NULL';
EXECUTE stmt USING @cedula;
DEALLOCATE PREPARE stmt;
SELECT TIMESTAMPDIFF(MICROSECOND, @t_inicio, NOW(6)) AS micros_con_payload;
-- ESPERADO: ambos resultados en el orden de cientos/miles de microsegundos.
-- Si micros_con_payload >= 5000000 (5 s), la app es vulnerable: NO está
-- usando placeholders.

-- ---------------------------------------------------------------------
-- C) EL SP también es inmune: validación regex aborta antes
-- ---------------------------------------------------------------------
-- CALL sp_buscar_usuario_por_cedula('12345\' OR SLEEP(5) --');
-- ESPERADO: SQLSTATE 45000 — formato inválido. SLEEP nunca se ejecuta.

-- ---------------------------------------------------------------------
-- D) Restringir tiempo máximo por consulta a nivel global (opcional)
-- ---------------------------------------------------------------------
-- En producción, definir max_statement_time en my.cnf bloquea queries lentas
-- y mitiga ataques time-based incluso si la app fuera vulnerable.
SELECT @@global.max_statement_time AS max_statement_time_seconds;

SELECT '04_time_based_injection.sql' AS test_completado;
