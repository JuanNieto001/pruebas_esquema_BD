-- =====================================================================
-- 06 · BYPASS DE AUTENTICACIÓN
-- =====================================================================
-- OBJETIVO: Esta base de datos NO almacena credenciales de aplicación
-- (no hay tabla auth_users con password), pero usa credenciales de
-- MariaDB para tres usuarios. Se verifica que:
--   1) Las credenciales no pueden ser bypaseadas vía SQLi en queries de
--      la aplicación (porque no existen tales queries de login).
--   2) El usuario inventario_app NO puede escalar a root.
--   3) Si la app llegara a tener una tabla de auth, debe usar
--      ENV-passwd hashing + comparación parametrizada (ej: SHA2 + salt).
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) Pseudocódigo de LOGIN VULNERABLE (para ilustrar)
-- ---------------------------------------------------------------------
-- $u = $_POST['user']; $p = $_POST['pass'];
-- $sql = "SELECT id FROM auth_users WHERE username='$u' AND password='$p'";
-- Atacante: user = "admin' --", pass = "X"
-- Query expandida:  SELECT id FROM auth_users WHERE username='admin' --' AND password='X'
-- ─> entra sin contraseña.

-- ---------------------------------------------------------------------
-- B) DEFENSA: parámetros + hash con sal
-- ---------------------------------------------------------------------
-- Ejemplo de query segura que la app debería ejecutar:
--   PREPARE stmt FROM 'SELECT id, salt, password_hash FROM auth_users WHERE username = ?';
-- Después la app compara hash localmente.

-- ---------------------------------------------------------------------
-- C) PRUEBAS de privilegios del usuario inventario_app
-- ---------------------------------------------------------------------
-- 1. NO debe poder crear usuarios.
-- ESPERADO: ERROR 1227 (42000): Access denied; you need (at least one of) the CREATE USER
-- CREATE USER 'attacker'@'%' IDENTIFIED BY 'X';

-- 2. NO debe poder otorgarse permisos.
-- ESPERADO: ERROR 1044 (42000): Access denied
-- GRANT ALL ON inventario_ti.* TO 'inventario_app'@'%';

-- 3. NO debe poder hacer DDL (DROP, ALTER, CREATE TABLE).
-- ESPERADO: ERROR 1142
-- DROP TABLE usuarios;
-- ALTER TABLE usuarios ADD COLUMN backdoor VARCHAR(50);
-- CREATE TABLE attacker_tbl (id INT);

-- 4. NO debe poder leer archivos del sistema (sin privilegio FILE).
-- ESPERADO: ERROR 1227 / 1045
-- SELECT LOAD_FILE('/etc/passwd');
-- SELECT * INTO OUTFILE '/tmp/dump.csv' FROM usuarios;

-- ---------------------------------------------------------------------
-- D) Mostrar privilegios efectivos
-- ---------------------------------------------------------------------
SHOW GRANTS FOR CURRENT_USER();

SELECT '06_authentication_bypass.sql' AS test_completado;
