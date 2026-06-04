-- Prueba: prepared statement vs payload de inyección.
USE inventario_ti;

-- 1. Insertar usuario de prueba real
INSERT INTO secretarias (nombre_secretaria) VALUES ('TEST_SEC');
INSERT INTO unidades (id_secretaria, nombre_unidad)
  SELECT id_secretaria, 'TEST_UND' FROM secretarias WHERE nombre_secretaria='TEST_SEC';
INSERT INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario)
  SELECT '99887766','PEPE','PRUEBA',u.id_unidad,1,1 FROM unidades u WHERE u.nombre_unidad='TEST_UND' LIMIT 1;

-- 2. Búsqueda LEGÍTIMA via prepared statement
SET @c := '99887766';
PREPARE stmt FROM 'SELECT id_usuario, cedula_usuario, primer_nombre_usuario FROM usuarios WHERE cedula_usuario = ?';
EXECUTE stmt USING @c;

-- 3. PAYLOAD de inyección clásica enviado como parámetro
SET @c := '99887766\' OR \'1\'=\'1';
EXECUTE stmt USING @c;
-- Esperado: 0 filas. El payload se trata como STRING, no como SQL.

-- 4. UNION-based payload
SET @c := '\' UNION SELECT 1,2,3 --';
EXECUTE stmt USING @c;

-- 5. Time-based payload
SET @t := NOW(6);
SET @c := '\' OR SLEEP(2) --';
EXECUTE stmt USING @c;
SELECT TIMESTAMPDIFF(MICROSECOND, @t, NOW(6)) AS micros_payload_timebased;
-- Esperado: < 100000 micros (no se ejecutó SLEEP)

DEALLOCATE PREPARE stmt;

-- 6. LIKE con escape (defensa contra wildcard injection)
SET @raw := '%';
SET @safe := REPLACE(REPLACE(@raw,'%','\\%'),'_','\\_');
PREPARE stmt FROM 'SELECT primer_apellido_usuario FROM usuarios WHERE primer_apellido_usuario LIKE CONCAT(?, ''%'') ESCAPE ''\\\\''';
EXECUTE stmt USING @safe;
DEALLOCATE PREPARE stmt;
-- Esperado: 0 filas (busca el literal '%')

-- Limpieza
DELETE FROM usuarios WHERE cedula_usuario='99887766';
DELETE FROM unidades WHERE nombre_unidad='TEST_UND';
DELETE FROM secretarias WHERE nombre_secretaria='TEST_SEC';

SELECT '=== PREPARED STATEMENTS OK ===' AS resultado;
