-- =====================================================================
-- Pruebas RBAC: login, asignación de roles, verificación de permisos
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- Setup: crear usuarios de prueba reales
-- ---------------------------------------------------------------------
INSERT IGNORE INTO secretarias (nombre_secretaria) VALUES ('SEC_RBAC_TEST');
INSERT IGNORE INTO unidades (id_secretaria, nombre_unidad)
  SELECT id_secretaria, 'UND_RBAC' FROM secretarias WHERE nombre_secretaria='SEC_RBAC_TEST';

INSERT IGNORE INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario)
SELECT '10000001','ADMIN','TEST',u.id_unidad,1,1 FROM unidades u WHERE nombre_unidad='UND_RBAC' LIMIT 1;
INSERT IGNORE INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario)
SELECT '10000002','SOPORTE','TEST',u.id_unidad,1,1 FROM unidades u WHERE nombre_unidad='UND_RBAC' LIMIT 1;
INSERT IGNORE INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario)
SELECT '10000003','CONSULTA','TEST',u.id_unidad,1,1 FROM unidades u WHERE nombre_unidad='UND_RBAC' LIMIT 1;

-- ---------------------------------------------------------------------
-- TEST 1: CHECK rechaza hash de password en texto plano
-- ---------------------------------------------------------------------
SELECT '=== TEST 1: CHECK rechaza password en texto plano ===' AS test;
INSERT INTO credenciales_aplicacion (id_usuario, username_aplicacion, password_hash)
  VALUES (1, 'admin', '123456');
-- ESPERADO: ERROR 4025 CONSTRAINT chk_cred_hash_no_plano

-- ---------------------------------------------------------------------
-- TEST 2: CHECK acepta hash bcrypt válido
-- ---------------------------------------------------------------------
SELECT '=== TEST 2: bcrypt hash aceptado ===' AS test;
INSERT INTO credenciales_aplicacion (id_usuario, username_aplicacion, password_hash, password_algoritmo)
  SELECT id_usuario, 'admin_test', '$2b$12$KIXyKvHC8FZcMHnFn6kKwOQzJyqIuY8WqLqM7eMxJ5L6dXxQ.jK4G', 'bcrypt'
  FROM usuarios WHERE cedula_usuario='10000001' LIMIT 1;

INSERT INTO credenciales_aplicacion (id_usuario, username_aplicacion, password_hash, password_algoritmo)
  SELECT id_usuario, 'soporte_test', '$argon2id$v=19$m=65536,t=3,p=4$abc123$xyzhash', 'argon2id'
  FROM usuarios WHERE cedula_usuario='10000002' LIMIT 1;

INSERT INTO credenciales_aplicacion (id_usuario, username_aplicacion, password_hash, password_algoritmo)
  SELECT id_usuario, 'consulta_test', '$2y$10$abcdefghijklmnopqrstuvwxyz1234567890ABCDEFGHIJKLMN.', 'bcrypt'
  FROM usuarios WHERE cedula_usuario='10000003' LIMIT 1;

-- ---------------------------------------------------------------------
-- TEST 3: CHECK rechaza username con caracteres especiales (SQLi)
-- ---------------------------------------------------------------------
SELECT '=== TEST 3: CHECK rechaza username con SQLi ===' AS test;
INSERT INTO credenciales_aplicacion (id_usuario, username_aplicacion, password_hash)
  SELECT id_usuario, 'admin'' OR ''1''=''1', '$2b$12$abc', FROM usuarios WHERE cedula_usuario='10000001' LIMIT 1;
-- ESPERADO: ERROR 4025 CONSTRAINT chk_cred_username

-- ---------------------------------------------------------------------
-- TEST 4: Asignar roles a usuarios
-- ---------------------------------------------------------------------
SELECT '=== TEST 4: Asignación de roles ===' AS test;
INSERT INTO usuario_roles (id_usuario, id_rol, motivo_asignacion)
SELECT u.id_usuario, r.id_rol, 'Asignación inicial'
  FROM usuarios u, roles_aplicacion r
 WHERE u.cedula_usuario='10000001' AND r.codigo_rol='ADMIN';

INSERT INTO usuario_roles (id_usuario, id_rol, motivo_asignacion)
SELECT u.id_usuario, r.id_rol, 'Asignación inicial'
  FROM usuarios u, roles_aplicacion r
 WHERE u.cedula_usuario='10000002' AND r.codigo_rol='SOPORTE_TI';

INSERT INTO usuario_roles (id_usuario, id_rol, motivo_asignacion)
SELECT u.id_usuario, r.id_rol, 'Asignación inicial'
  FROM usuarios u, roles_aplicacion r
 WHERE u.cedula_usuario='10000003' AND r.codigo_rol='CONSULTA';

-- ---------------------------------------------------------------------
-- TEST 5: Vista de permisos efectivos por usuario
-- ---------------------------------------------------------------------
SELECT '=== TEST 5: Permisos efectivos del ADMIN ===' AS test;
SELECT cedula_usuario, codigo_rol, COUNT(DISTINCT codigo_permiso) AS num_permisos
  FROM v_permisos_efectivos_usuario
 WHERE cedula_usuario='10000001'
 GROUP BY cedula_usuario, codigo_rol;

SELECT '=== TEST 5b: Permisos efectivos del SOPORTE ===' AS test;
SELECT cedula_usuario, codigo_rol, COUNT(DISTINCT codigo_permiso) AS num_permisos
  FROM v_permisos_efectivos_usuario
 WHERE cedula_usuario='10000002'
 GROUP BY cedula_usuario, codigo_rol;

SELECT '=== TEST 5c: Permisos efectivos del CONSULTA ===' AS test;
SELECT cedula_usuario, codigo_rol, COUNT(DISTINCT codigo_permiso) AS num_permisos
  FROM v_permisos_efectivos_usuario
 WHERE cedula_usuario='10000003'
 GROUP BY cedula_usuario, codigo_rol;

-- ---------------------------------------------------------------------
-- TEST 6: Función fn_usuario_tiene_permiso
-- ---------------------------------------------------------------------
SELECT '=== TEST 6: Función verifica permisos atómicos ===' AS test;
SELECT
  (SELECT id_usuario FROM usuarios WHERE cedula_usuario='10000001') AS admin_id,
  fn_usuario_tiene_permiso((SELECT id_usuario FROM usuarios WHERE cedula_usuario='10000001'), 'usuarios.crear') AS admin_puede_crear_usuarios,
  fn_usuario_tiene_permiso((SELECT id_usuario FROM usuarios WHERE cedula_usuario='10000001'), 'seguridad.admin')  AS admin_puede_administrar,
  fn_usuario_tiene_permiso((SELECT id_usuario FROM usuarios WHERE cedula_usuario='10000002'), 'usuarios.eliminar') AS soporte_puede_eliminar_usuarios,
  fn_usuario_tiene_permiso((SELECT id_usuario FROM usuarios WHERE cedula_usuario='10000002'), 'equipos.crear') AS soporte_puede_crear_equipos,
  fn_usuario_tiene_permiso((SELECT id_usuario FROM usuarios WHERE cedula_usuario='10000003'), 'equipos.crear') AS consulta_puede_crear_equipos,
  fn_usuario_tiene_permiso((SELECT id_usuario FROM usuarios WHERE cedula_usuario='10000003'), 'equipos.ver') AS consulta_puede_ver_equipos;

-- ---------------------------------------------------------------------
-- TEST 7: SP de login - usuario no existe
-- ---------------------------------------------------------------------
SELECT '=== TEST 7: Login con usuario inexistente ===' AS test;
CALL sp_intentar_login('fantasma', '$2b$12$x', '127.0.0.1', 'Mozilla/test', @r, @id);
SELECT @r AS resultado, @id AS id_usuario;

-- ---------------------------------------------------------------------
-- TEST 8: SP de login - password incorrecta
-- ---------------------------------------------------------------------
SELECT '=== TEST 8: Login con password incorrecta ===' AS test;
CALL sp_intentar_login('admin_test', '$2b$12$wrong_hash', '127.0.0.1', 'Mozilla/test', @r, @id);
SELECT @r AS resultado, @id AS id_usuario;

-- ---------------------------------------------------------------------
-- TEST 9: SP de login - éxito
-- ---------------------------------------------------------------------
SELECT '=== TEST 9: Login exitoso ===' AS test;
CALL sp_intentar_login('admin_test', '$2b$12$KIXyKvHC8FZcMHnFn6kKwOQzJyqIuY8WqLqM7eMxJ5L6dXxQ.jK4G', '127.0.0.1', 'Mozilla/test', @r, @id);
SELECT @r AS resultado, @id AS id_usuario;

-- ---------------------------------------------------------------------
-- TEST 10: SP de login - inyección SQL en username
-- ---------------------------------------------------------------------
SELECT '=== TEST 10: SP rechaza SQLi en username ===' AS test;
CALL sp_intentar_login('admin'' OR ''1''=''1', '$2b$12$x', '127.0.0.1', 'attacker', @r, @id);
SELECT @r AS resultado, @id AS id_usuario;

-- ---------------------------------------------------------------------
-- TEST 11: Función rechaza código de permiso mal formado
-- ---------------------------------------------------------------------
SELECT '=== TEST 11: Función rechaza permiso mal formado ===' AS test;
SELECT fn_usuario_tiene_permiso(1, 'permiso-invalido-con-guion') AS deberia_fallar;
-- ESPERADO: SIGNAL 45000

-- ---------------------------------------------------------------------
-- TEST 12: Auditoría de intentos de login
-- ---------------------------------------------------------------------
SELECT '=== TEST 12: Historial de intentos de login ===' AS test;
SELECT username_intento, exitoso, motivo_fallo, intento_at
  FROM intentos_login
 ORDER BY intento_at DESC
 LIMIT 10;

-- ---------------------------------------------------------------------
-- TEST 13: Permisos por rol (matriz)
-- ---------------------------------------------------------------------
SELECT '=== TEST 13: Matriz de roles vs cantidad de permisos ===' AS test;
SELECT r.codigo_rol, COUNT(rp.id_permiso) AS num_permisos
  FROM roles_aplicacion r
  LEFT JOIN rol_permisos rp ON rp.id_rol = r.id_rol
 GROUP BY r.codigo_rol
 ORDER BY num_permisos DESC;

-- ---------------------------------------------------------------------
-- Limpieza
-- ---------------------------------------------------------------------
DELETE FROM usuario_roles WHERE id_usuario IN (SELECT id_usuario FROM usuarios WHERE cedula_usuario LIKE '1000000_');
DELETE FROM credenciales_aplicacion WHERE id_usuario IN (SELECT id_usuario FROM usuarios WHERE cedula_usuario LIKE '1000000_');
DELETE FROM intentos_login WHERE username_intento IN ('admin_test','soporte_test','consulta_test','fantasma','admin'' OR ''1''=''1');
DELETE FROM usuarios WHERE cedula_usuario LIKE '1000000_';
DELETE FROM unidades WHERE nombre_unidad='UND_RBAC';
DELETE FROM secretarias WHERE nombre_secretaria='SEC_RBAC_TEST';

SELECT '=== FIN PRUEBAS RBAC ===' AS test;
