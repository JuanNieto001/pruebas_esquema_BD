-- =====================================================================
-- 01 · SQL INJECTION CLÁSICA (tautologías OR '1'='1')
-- =====================================================================
-- OBJETIVO: Verificar que el SP parametrizado y la validación regex de la
-- columna `cedula_usuario` rechazan tautologías que en una query construida
-- por concatenación devolverían toda la tabla.
--
-- USUARIO DE PRUEBA: inventario_app
-- TABLAS PROBADAS:  usuarios, correos, equipos, audit_log
-- PAYLOADS:         ' OR '1'='1, ' OR 1=1--, admin'--
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) Simulación INSEGURA (NO ejecutable como sentencia normal, mostrada
--    para ilustrar lo que NO se debe hacer en la aplicación).
-- ---------------------------------------------------------------------
-- Pseudocódigo PHP/Python vulnerable:
--   $cedula = $_GET['cedula'];                          -- atacante envía: ' OR '1'='1
--   $sql = "SELECT * FROM usuarios WHERE cedula_usuario = '$cedula'";
--   $result = $db->query($sql);
-- Resultado: la query expandida es
--   SELECT * FROM usuarios WHERE cedula_usuario = '' OR '1'='1'
-- Que devuelve TODAS las filas.

-- ---------------------------------------------------------------------
-- B) Defensa REAL — Stored Procedure parametrizado
-- ---------------------------------------------------------------------

-- Caso 1: cédula válida → debe devolver 0 filas (sin datos) o el usuario real.
CALL sp_buscar_usuario_por_cedula('12345678');

-- Caso 2: payload de inyección clásica → debe LANZAR ERROR (SIGNAL 45000).
-- Esperado: ERROR 1644 (45000): Cédula con formato inválido
-- Comentado para no abortar el script. Descomentar para verificar:
-- CALL sp_buscar_usuario_por_cedula('\' OR \'1\'=\'1');

-- Caso 3: payload con comentario → mismo resultado: rechazo por formato.
-- CALL sp_buscar_usuario_por_cedula('admin\'--');

-- Caso 4: cadena vacía → rechazada por el CHECK constraint.
-- CALL sp_buscar_usuario_por_cedula('');

-- ---------------------------------------------------------------------
-- C) Verificación: el CHECK constraint rechaza inyección directa en INSERT
-- ---------------------------------------------------------------------
-- Este INSERT debe FALLAR (CHECK violation) — la cédula contiene comillas.
-- ERROR 4025 (23000): CONSTRAINT chk_usuarios_cedula failed
-- INSERT INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario)
-- VALUES ('\' OR \'1\'=\'1', 'X', 'Y', 1, 1, 1);

-- ---------------------------------------------------------------------
-- D) Verificación de exposición de privilegios
-- ---------------------------------------------------------------------
-- El usuario inventario_app NO debe poder leer audit_log (REVOKE en V300)
-- ESPERADO: ERROR 1142 SELECT command denied to user 'inventario_app'
-- SELECT * FROM audit_log LIMIT 1;

SELECT '01_sql_injection_classic.sql' AS test_completado;
