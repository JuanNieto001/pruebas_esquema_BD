-- =====================================================================
-- V008 — RBAC: Roles, Permisos, Credenciales y Sesiones de Aplicación
-- =====================================================================
-- Control de acceso a nivel APLICACIÓN (distinto de los usuarios DB de MariaDB).
-- Modelo clásico RBAC: usuarios ↔ roles ↔ permisos.
-- Cada permiso es atómico (ej: 'usuarios.crear', 'equipos.editar').
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

-- ---------------------------------------------------------------------
-- 1. Módulos de la aplicación (agrupan permisos)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS modulos_aplicacion (
  id_modulo          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo_modulo      VARCHAR(50)  NOT NULL,
  nombre_modulo      VARCHAR(100) NOT NULL,
  descripcion_modulo VARCHAR(255) NULL,
  orden_modulo       INT UNSIGNED NOT NULL DEFAULT 0,
  activo_modulo      TINYINT(1) UNSIGNED NOT NULL DEFAULT 1,
  created_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_modulo),
  UNIQUE KEY uq_modulo_codigo (codigo_modulo),
  CONSTRAINT chk_modulo_activo CHECK (activo_modulo IN (0,1)),
  CONSTRAINT chk_modulo_codigo CHECK (codigo_modulo REGEXP '^[A-Z_]{3,50}$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Módulos de la aplicación (Usuarios, Equipos, Reportes...).';

-- ---------------------------------------------------------------------
-- 2. Permisos atómicos
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS permisos_aplicacion (
  id_permiso          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_modulo           INT UNSIGNED NOT NULL,
  codigo_permiso      VARCHAR(100) NOT NULL,
  nombre_permiso      VARCHAR(150) NOT NULL,
  descripcion_permiso VARCHAR(255) NULL,
  tipo_accion         ENUM('ver','crear','editar','eliminar','exportar','aprobar','admin') NOT NULL,
  es_permiso_sistema  TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_permiso),
  UNIQUE KEY uq_permiso_codigo (codigo_permiso),
  KEY idx_permiso_modulo (id_modulo),
  KEY idx_permiso_tipo (tipo_accion),
  CONSTRAINT chk_permiso_sistema CHECK (es_permiso_sistema IN (0,1)),
  CONSTRAINT chk_permiso_codigo CHECK (codigo_permiso REGEXP '^[a-z_]+\\.[a-z_]+$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Permisos atómicos formato modulo.accion (ej: usuarios.crear).';

-- ---------------------------------------------------------------------
-- 3. Roles de la aplicación
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS roles_aplicacion (
  id_rol           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo_rol       VARCHAR(50)  NOT NULL,
  nombre_rol       VARCHAR(100) NOT NULL,
  descripcion_rol  VARCHAR(255) NULL,
  es_rol_sistema   TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  activo_rol       TINYINT(1) UNSIGNED NOT NULL DEFAULT 1,
  created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at       DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_rol),
  UNIQUE KEY uq_rol_codigo (codigo_rol),
  CONSTRAINT chk_rol_sistema CHECK (es_rol_sistema IN (0,1)),
  CONSTRAINT chk_rol_activo  CHECK (activo_rol IN (0,1)),
  CONSTRAINT chk_rol_codigo  CHECK (codigo_rol REGEXP '^[A-Z_]{3,50}$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Roles de la aplicación (Administrador, Soporte, Consulta...).';

-- ---------------------------------------------------------------------
-- 4. Pivote rol ↔ permisos (N:M)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS rol_permisos (
  id_rol_permiso INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_rol         INT UNSIGNED NOT NULL,
  id_permiso     INT UNSIGNED NOT NULL,
  asignado_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  asignado_por   INT UNSIGNED NULL,
  PRIMARY KEY (id_rol_permiso),
  UNIQUE KEY uq_rol_permiso (id_rol, id_permiso),
  KEY idx_rp_permiso (id_permiso),
  KEY idx_rp_asignado_por (asignado_por)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Asignación de permisos a roles (N:M).';

-- ---------------------------------------------------------------------
-- 5. Pivote usuario ↔ roles (N:M) con vigencia
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS usuario_roles (
  id_usuario_rol     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario         INT UNSIGNED NOT NULL,
  id_rol             INT UNSIGNED NOT NULL,
  fecha_asignacion   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_expiracion   DATETIME     NULL,
  asignado_por       INT UNSIGNED NULL,
  motivo_asignacion  VARCHAR(255) NULL,
  activo_asignacion  TINYINT(1) UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (id_usuario_rol),
  UNIQUE KEY uq_usuario_rol (id_usuario, id_rol),
  KEY idx_ur_rol (id_rol),
  KEY idx_ur_asignado_por (asignado_por),
  KEY idx_ur_vigencia (activo_asignacion, fecha_expiracion),
  CONSTRAINT chk_ur_activo CHECK (activo_asignacion IN (0,1)),
  CONSTRAINT chk_ur_fechas CHECK (fecha_expiracion IS NULL OR fecha_expiracion > fecha_asignacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Roles asignados a usuarios. Soporta roles temporales con expiración.';

-- ---------------------------------------------------------------------
-- 6. Credenciales de aplicación (separadas de usuarios por seguridad)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS credenciales_aplicacion (
  id_credencial            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario               INT UNSIGNED NOT NULL,
  username_aplicacion      VARCHAR(100) NOT NULL,
  password_hash            VARCHAR(255) NOT NULL,
  password_algoritmo       ENUM('bcrypt','argon2id','scrypt') NOT NULL DEFAULT 'bcrypt',
  mfa_secret_encrypted     VARCHAR(255) NULL,
  mfa_habilitado           TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  mfa_backup_codes_hash    TEXT         NULL,
  intentos_fallidos        TINYINT UNSIGNED NOT NULL DEFAULT 0,
  bloqueado_hasta          DATETIME     NULL,
  password_cambiado_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  password_expira_at       DATETIME     NULL,
  forzar_cambio_password   TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  ultimo_login_at          DATETIME     NULL,
  ultimo_login_ip          VARCHAR(45)  NULL,
  ultimo_login_exitoso_at  DATETIME     NULL,
  created_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at               DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_credencial),
  UNIQUE KEY uq_cred_usuario (id_usuario),
  UNIQUE KEY uq_cred_username (username_aplicacion),
  CONSTRAINT chk_cred_mfa CHECK (mfa_habilitado IN (0,1)),
  CONSTRAINT chk_cred_forzar CHECK (forzar_cambio_password IN (0,1)),
  CONSTRAINT chk_cred_username CHECK (username_aplicacion REGEXP '^[a-zA-Z0-9_.\\-]{3,100}$'),
  CONSTRAINT chk_cred_hash_no_plano CHECK (
    -- bcrypt: $2y$/$2a$/$2b$ — argon2 (i/d/id): $argon2id$ — scrypt: $scrypt$
    password_hash REGEXP '^\\$(2[ayb]|argon2(i|d|id)?|scrypt)\\$'
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Credenciales aplicativas. password_hash con formato bcrypt/argon2 verificado por CHECK.';

-- ---------------------------------------------------------------------
-- 7. Histórico de intentos de login (incluye fallidos — para auditoría)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS intentos_login (
  id_intento        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  username_intento  VARCHAR(100) NOT NULL,
  id_usuario        INT UNSIGNED NULL,
  ip_origen         VARCHAR(45)  NULL,
  user_agent        VARCHAR(500) NULL,
  exitoso           TINYINT(1) UNSIGNED NOT NULL,
  motivo_fallo      VARCHAR(100) NULL,
  intento_at        DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id_intento),
  KEY idx_intentos_username_fecha (username_intento, intento_at),
  KEY idx_intentos_ip_fecha (ip_origen, intento_at),
  KEY idx_intentos_usuario (id_usuario),
  CONSTRAINT chk_intento_exitoso CHECK (exitoso IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Auditoría de intentos de login (exitosos y fallidos).';

-- ---------------------------------------------------------------------
-- 8. Sesiones activas
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sesiones_aplicacion (
  id_sesion             CHAR(64)    NOT NULL,
  id_usuario            INT UNSIGNED NOT NULL,
  ip_origen             VARCHAR(45) NULL,
  user_agent            VARCHAR(500) NULL,
  iniciada_at           DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  expira_at             DATETIME(6) NOT NULL,
  ultima_actividad_at   DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  cerrada_at            DATETIME(6) NULL,
  motivo_cierre         ENUM('logout','expiracion','forzado','password_cambiado') NULL,
  PRIMARY KEY (id_sesion),
  KEY idx_sesiones_usuario (id_usuario),
  KEY idx_sesiones_expira (expira_at),
  KEY idx_sesiones_actividad (ultima_actividad_at),
  CONSTRAINT chk_sesion_fechas CHECK (expira_at > iniciada_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Sesiones activas de la aplicación.';

-- ---------------------------------------------------------------------
-- 9. FOREIGN KEYS
-- ---------------------------------------------------------------------
ALTER TABLE permisos_aplicacion
  ADD CONSTRAINT fk_permiso_modulo
    FOREIGN KEY (id_modulo) REFERENCES modulos_aplicacion(id_modulo)
    ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE rol_permisos
  ADD CONSTRAINT fk_rp_rol
    FOREIGN KEY (id_rol) REFERENCES roles_aplicacion(id_rol)
    ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_rp_permiso
    FOREIGN KEY (id_permiso) REFERENCES permisos_aplicacion(id_permiso)
    ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_rp_asignado_por
    FOREIGN KEY (asignado_por) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE usuario_roles
  ADD CONSTRAINT fk_ur_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_ur_rol
    FOREIGN KEY (id_rol) REFERENCES roles_aplicacion(id_rol)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_ur_asignado_por
    FOREIGN KEY (asignado_por) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE credenciales_aplicacion
  ADD CONSTRAINT fk_cred_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE intentos_login
  ADD CONSTRAINT fk_intento_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE sesiones_aplicacion
  ADD CONSTRAINT fk_sesion_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE ON DELETE CASCADE;

-- ---------------------------------------------------------------------
-- 10. Vista útil: permisos efectivos por usuario (joins resueltos)
-- ---------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_permisos_efectivos_usuario AS
SELECT
  u.id_usuario,
  u.cedula_usuario,
  CONCAT_WS(' ', u.primer_nombre_usuario, u.primer_apellido_usuario) AS nombre_completo,
  r.id_rol,
  r.codigo_rol,
  r.nombre_rol,
  p.id_permiso,
  p.codigo_permiso,
  p.tipo_accion,
  m.codigo_modulo,
  ur.fecha_expiracion AS rol_expira_at
FROM usuarios u
JOIN usuario_roles ur
  ON ur.id_usuario = u.id_usuario
 AND ur.activo_asignacion = 1
 AND (ur.fecha_expiracion IS NULL OR ur.fecha_expiracion > NOW())
JOIN roles_aplicacion r
  ON r.id_rol = ur.id_rol
 AND r.activo_rol = 1
 AND r.deleted_at IS NULL
JOIN rol_permisos rp
  ON rp.id_rol = r.id_rol
JOIN permisos_aplicacion p
  ON p.id_permiso = rp.id_permiso
JOIN modulos_aplicacion m
  ON m.id_modulo = p.id_modulo
 AND m.activo_modulo = 1
WHERE u.deleted_at IS NULL;

-- ---------------------------------------------------------------------
-- 11. Stored procedure: verificar si un usuario tiene un permiso
-- ---------------------------------------------------------------------
DELIMITER //

CREATE OR REPLACE FUNCTION fn_usuario_tiene_permiso(
  p_id_usuario INT UNSIGNED,
  p_codigo_permiso VARCHAR(100)
) RETURNS TINYINT(1)
  DETERMINISTIC
  READS SQL DATA
  SQL SECURITY INVOKER
  COMMENT 'Devuelve 1 si el usuario tiene el permiso indicado, 0 si no.'
BEGIN
  DECLARE v_tiene TINYINT(1);

  IF p_codigo_permiso NOT REGEXP '^[a-z_]+\\.[a-z_]+$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Código de permiso inválido';
  END IF;

  SELECT COUNT(*) > 0 INTO v_tiene
    FROM v_permisos_efectivos_usuario
   WHERE id_usuario = p_id_usuario
     AND codigo_permiso = p_codigo_permiso
   LIMIT 1;

  RETURN COALESCE(v_tiene, 0);
END //

CREATE OR REPLACE PROCEDURE sp_intentar_login(
  IN p_username VARCHAR(100),
  IN p_password_hash_candidato VARCHAR(255),
  IN p_ip VARCHAR(45),
  IN p_user_agent VARCHAR(500),
  OUT p_resultado VARCHAR(50),
  OUT p_id_usuario INT UNSIGNED
)
  COMMENT 'Valida login. La app debe pasar el hash de password ya calculado (NUNCA texto plano).'
  SQL SECURITY INVOKER
proc_login: BEGIN
  DECLARE v_id_usuario INT UNSIGNED;
  DECLARE v_hash_almacenado VARCHAR(255);
  DECLARE v_intentos TINYINT UNSIGNED;
  DECLARE v_bloqueado_hasta DATETIME;

  -- Validación de entrada: si username inválido, salir inmediatamente
  IF p_username IS NULL OR p_username NOT REGEXP '^[a-zA-Z0-9_.\\-]{3,100}$' THEN
    SET p_resultado = 'username_invalido';
    SET p_id_usuario = NULL;
    INSERT INTO intentos_login (username_intento, ip_origen, user_agent, exitoso, motivo_fallo)
      VALUES (COALESCE(p_username, '(null)'), p_ip, p_user_agent, 0, 'username_invalido');
    LEAVE proc_login;
  END IF;

  SELECT id_usuario, password_hash, intentos_fallidos, bloqueado_hasta
    INTO v_id_usuario, v_hash_almacenado, v_intentos, v_bloqueado_hasta
    FROM credenciales_aplicacion
   WHERE username_aplicacion = p_username
     AND deleted_at IS NULL
   LIMIT 1;

  IF v_id_usuario IS NULL THEN
    SET p_resultado = 'usuario_no_existe';
    SET p_id_usuario = NULL;
    INSERT INTO intentos_login (username_intento, ip_origen, user_agent, exitoso, motivo_fallo)
      VALUES (p_username, p_ip, p_user_agent, 0, 'usuario_no_existe');
  ELSEIF v_bloqueado_hasta IS NOT NULL AND v_bloqueado_hasta > NOW() THEN
    SET p_resultado = 'usuario_bloqueado';
    SET p_id_usuario = v_id_usuario;
    INSERT INTO intentos_login (username_intento, id_usuario, ip_origen, user_agent, exitoso, motivo_fallo)
      VALUES (p_username, v_id_usuario, p_ip, p_user_agent, 0, 'usuario_bloqueado');
  ELSEIF v_hash_almacenado <> p_password_hash_candidato THEN
    UPDATE credenciales_aplicacion
       SET intentos_fallidos = intentos_fallidos + 1,
           bloqueado_hasta = CASE WHEN intentos_fallidos + 1 >= 5
                                  THEN DATE_ADD(NOW(), INTERVAL 15 MINUTE)
                                  ELSE bloqueado_hasta END
     WHERE id_usuario = v_id_usuario;
    SET p_resultado = 'password_incorrecta';
    SET p_id_usuario = v_id_usuario;
    INSERT INTO intentos_login (username_intento, id_usuario, ip_origen, user_agent, exitoso, motivo_fallo)
      VALUES (p_username, v_id_usuario, p_ip, p_user_agent, 0, 'password_incorrecta');
  ELSE
    UPDATE credenciales_aplicacion
       SET intentos_fallidos = 0,
           bloqueado_hasta = NULL,
           ultimo_login_at = NOW(),
           ultimo_login_ip = p_ip,
           ultimo_login_exitoso_at = NOW()
     WHERE id_usuario = v_id_usuario;
    SET p_resultado = 'exito';
    SET p_id_usuario = v_id_usuario;
    INSERT INTO intentos_login (username_intento, id_usuario, ip_origen, user_agent, exitoso)
      VALUES (p_username, v_id_usuario, p_ip, p_user_agent, 1);
  END IF;
END proc_login //

DELIMITER ;

-- ---------------------------------------------------------------------
-- 12. Permisos para los usuarios DB sobre las nuevas tablas
-- ---------------------------------------------------------------------
-- Las nuevas tablas heredan el GRANT inventario_ti.* del bootstrap.
-- Pero credenciales_aplicacion contiene hashes — solo la app debe leerla.
-- (En este esquema, inventario_ro NO debería ver password_hash.)
-- LIMITACIÓN: REVOKE específico requeriría refactor de bootstrap.
-- Se aplica defense-in-depth: la app debe EXCLUIR password_hash en sus SELECT.

FLUSH PRIVILEGES;
