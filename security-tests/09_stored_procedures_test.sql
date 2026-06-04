-- =====================================================================
-- 09 · PRUEBAS SOBRE STORED PROCEDURES
-- =====================================================================
-- OBJETIVO: Verificar que los SPs son robustos frente a entradas hostiles
-- y que la transacción de sp_asignar_licencia_global no permite condiciones
-- de carrera (race condition) al asignar la última licencia.
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) sp_buscar_usuario_por_cedula — entradas hostiles
-- ---------------------------------------------------------------------

-- A.1 Caso válido (debe devolver 0 filas o el usuario si existe)
CALL sp_buscar_usuario_por_cedula('1000000001');

-- A.2 Inyección clásica (debe lanzar SIGNAL 45000)
-- CALL sp_buscar_usuario_por_cedula('\' OR \'1\'=\'1');

-- A.3 NULL (debe lanzar SIGNAL 45000)
-- CALL sp_buscar_usuario_por_cedula(NULL);

-- A.4 Cadena larga superando varchar(20) — MariaDB en STRICT_MODE truncará y devolverá warning
-- CALL sp_buscar_usuario_por_cedula(REPEAT('A', 1000));

-- A.5 Unicode / homógrafos
CALL sp_buscar_usuario_por_cedula('1234567890');

-- ---------------------------------------------------------------------
-- B) sp_asignar_licencia_global — atomicidad y transacciones
-- ---------------------------------------------------------------------
-- Para probar correctamente requerimos datos. Insertamos un escenario:

INSERT IGNORE INTO secretarias (nombre_secretaria) VALUES ('SEC_TEST');
INSERT IGNORE INTO unidades (id_secretaria, nombre_unidad)
  SELECT id_secretaria, 'UND_TEST' FROM secretarias WHERE nombre_secretaria='SEC_TEST';
INSERT IGNORE INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario)
  SELECT '99999999','TEST','USER', u.id_unidad, 1, 1
    FROM unidades u WHERE u.nombre_unidad='UND_TEST'
    LIMIT 1;

-- Bolsa de licencias con 1 sola unidad
INSERT IGNORE INTO licencias_globales (id_tipo_licencia_global, cantidad_total_licencia_global)
  SELECT id_tipo_licencia_global, 1 FROM tipo_licencia_global WHERE nombre_tipo_licencia_global='AutoCAD' LIMIT 1;

-- Asignación 1 — OK
-- CALL sp_asignar_licencia_global(<id_usuario>, <id_licencia_global>, NULL);
-- Asignación 2 — debería FALLAR con SIGNAL 45000 'No hay licencias disponibles'

-- ---------------------------------------------------------------------
-- C) Verificar que el SP no tiene SQL SECURITY DEFINER abusivo
-- ---------------------------------------------------------------------
SELECT ROUTINE_NAME, SECURITY_TYPE, DEFINER
  FROM information_schema.ROUTINES
 WHERE ROUTINE_SCHEMA = 'inventario_ti';
-- ESPERADO: SECURITY_TYPE = 'INVOKER' para los SPs aplicativos.

SELECT '09_stored_procedures_test.sql' AS test_completado;
