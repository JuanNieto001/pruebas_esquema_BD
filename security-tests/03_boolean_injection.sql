-- =====================================================================
-- 03 · BOOLEAN-BASED BLIND SQL INJECTION
-- =====================================================================
-- OBJETIVO: Demostrar que parámetros tipados impiden la inferencia
-- bit-a-bit usando condiciones booleanas (' AND 1=1, ' AND 1=2).
--
-- TÉCNICA DEL ATAQUE: el atacante observa si la respuesta cambia entre
-- una condición que es siempre verdadera y una siempre falsa, y con eso
-- extrae datos un bit cada vez.
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) PAYLOADS típicos (sólo ilustrativos — NO ejecutables como SQL plano)
-- ---------------------------------------------------------------------
--   '/*  → corta la query
--   ' AND 1=1 --                 (verdadero)
--   ' AND 1=2 --                 (falso)
--   ' AND SUBSTRING((SELECT password FROM mysql.user LIMIT 1),1,1) = 'a' --
--   ' AND ASCII(SUBSTRING(@@version,1,1)) > 50 --

-- ---------------------------------------------------------------------
-- B) DEFENSA: PREPARE + EXECUTE USING (placeholder ?)
-- ---------------------------------------------------------------------
SET @nombre_input := 'PEPE';
PREPARE stmt FROM 'SELECT id_usuario FROM usuarios WHERE primer_nombre_usuario = ? AND deleted_at IS NULL';
EXECUTE stmt USING @nombre_input;
DEALLOCATE PREPARE stmt;

-- Payload booleano enviado como STRING literal:
SET @nombre_input := 'PEPE\' AND 1=1 --';
PREPARE stmt FROM 'SELECT id_usuario FROM usuarios WHERE primer_nombre_usuario = ? AND deleted_at IS NULL';
EXECUTE stmt USING @nombre_input;   -- 0 filas: el motor busca literalmente esa cadena
DEALLOCATE PREPARE stmt;

SET @nombre_input := 'PEPE\' AND 1=2 --';
PREPARE stmt FROM 'SELECT id_usuario FROM usuarios WHERE primer_nombre_usuario = ? AND deleted_at IS NULL';
EXECUTE stmt USING @nombre_input;   -- 0 filas: idéntico al anterior
DEALLOCATE PREPARE stmt;

-- ---------------------------------------------------------------------
-- C) COMPROBACIÓN: la diferencia entre TRUE/FALSE NO es observable
--    porque ambas consultas devuelven 0 filas. Sin diferencia observable
--    el atacante no puede inferir información bit-a-bit.
-- ---------------------------------------------------------------------

SELECT '03_boolean_injection.sql' AS test_completado;
