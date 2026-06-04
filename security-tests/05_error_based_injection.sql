-- =====================================================================
-- 05 · ERROR-BASED SQL INJECTION
-- =====================================================================
-- OBJETIVO: Verificar que los mensajes de error de MariaDB no exponen
-- estructura interna ni se concatenan en respuestas al cliente.
--
-- PAYLOADS típicos:
--   ' AND extractvalue(1, concat(0x7e, (SELECT @@version))) --
--   ' AND updatexml(1, concat(0x7e, (SELECT user())), 1) --
--   ' AND (SELECT 1 FROM (SELECT count(*),concat(version(),floor(rand(0)*2))x FROM information_schema.tables GROUP BY x)a) --
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) DEMOSTRACIÓN del payload extractvalue (NO inyectado)
-- ---------------------------------------------------------------------
-- Si la app expone este error completo, el atacante ve la versión:
--   ERROR 1105 (HY000): XPATH syntax error: '~10.11.4-MariaDB'
SELECT EXTRACTVALUE(1, CONCAT(0x7e, (SELECT VERSION())));
-- Mitigación: la aplicación NUNCA debe devolver el mensaje SQL crudo al cliente.

-- ---------------------------------------------------------------------
-- B) PAYLOAD inyectado vía parámetro tipado — el error nunca se dispara
-- ---------------------------------------------------------------------
SET @input := '\' AND extractvalue(1, concat(0x7e,(SELECT @@version))) --';
PREPARE stmt FROM 'SELECT id_equipo FROM equipos WHERE serial = ?';
EXECUTE stmt USING @input;
DEALLOCATE PREPARE stmt;
-- Resultado: 0 filas. extractvalue() jamás se ejecutó.

-- ---------------------------------------------------------------------
-- C) RECOMENDACIONES PARA LA APLICACIÓN (a documentar en el equipo)
-- ---------------------------------------------------------------------
-- 1) NUNCA hacer echo / print del error SQL al usuario final.
-- 2) Mapear el código SQLSTATE a un mensaje genérico ("Error procesando solicitud").
-- 3) Loguear el error real solo en el servidor (rotando archivos).
-- 4) Devolver HTTP 500 sin detalles; HTTP 400 si la validación pre-DB falló.
-- 5) Configurar log_warnings y log_error en MariaDB hacia archivo, no a stderr.

SHOW VARIABLES LIKE 'log_warnings';
SHOW VARIABLES LIKE 'log_error';

SELECT '05_error_based_injection.sql' AS test_completado;
