-- =====================================================================
-- V300 — Alteraciones de seguridad: auditoría, vistas, SPs, triggers
-- =====================================================================
-- Esta migración aplica los hardenings derivados de la auditoría:
--   1) Tabla audit_log
--   2) Vistas seguras (SQL SECURITY DEFINER)
--   3) Stored procedure parametrizado (defensa contra SQLi)
--   4) Triggers de auditoría sobre tablas sensibles
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

-- ---------------------------------------------------------------------
-- 1) Tabla de auditoría (cambios en tablas sensibles)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS audit_log (
  id_audit    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ts          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  db_user     VARCHAR(100)    NOT NULL,
  client_host VARCHAR(255)    NULL,
  table_name  VARCHAR(64)     NOT NULL,
  action      ENUM('INSERT','UPDATE','DELETE') NOT NULL,
  row_pk      VARCHAR(64)     NULL,
  old_data    JSON            NULL,
  new_data    JSON            NULL,
  PRIMARY KEY (id_audit),
  KEY idx_audit_ts (ts),
  KEY idx_audit_table_action (table_name, action),
  KEY idx_audit_user (db_user)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Log de auditoría de cambios en tablas sensibles.';

-- ---------------------------------------------------------------------
-- 2) Vistas seguras — SQL SECURITY DEFINER permite limitar columnas
--    expuestas al usuario inventario_ro sin darle SELECT directo a tablas.
-- ---------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_usuarios_activos AS
SELECT u.id_usuario, u.cedula_usuario,
       CONCAT_WS(' ', u.primer_nombre_usuario, u.segundo_nombre_usuario,
                       u.primer_apellido_usuario, u.segundo_apellido_usuario) AS nombre_completo,
       s.nombre_secretaria, un.nombre_unidad, tv.nombre_tipo_vinculacion,
       eu.nombre_estado_usuario
  FROM usuarios u
  JOIN unidades un      ON un.id_unidad = u.id_unidad
  JOIN secretarias s    ON s.id_secretaria = un.id_secretaria
  JOIN tipo_vinculacion tv ON tv.id_tipo_vinculacion = u.id_tipo_vinculacion
  JOIN estado_usuario eu  ON eu.id_estado_usuario = u.id_estado_usuario
 WHERE u.deleted_at IS NULL
   AND eu.nombre_estado_usuario = 'Activo';

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_licencias_disponibles AS
SELECT lg.id_licencia_global,
       tlg.nombre_tipo_licencia_global AS software,
       lg.cantidad_total_licencia_global AS total,
       COUNT(ulg.id_usuario_licencia_global) AS asignadas_activas,
       (lg.cantidad_total_licencia_global - COUNT(ulg.id_usuario_licencia_global)) AS disponibles,
       lg.fecha_fin_vigencia_licencia_global
  FROM licencias_globales lg
  JOIN tipo_licencia_global tlg ON tlg.id_tipo_licencia_global = lg.id_tipo_licencia_global
  LEFT JOIN usuario_licencias_global ulg
    ON ulg.id_licencia_global = lg.id_licencia_global
   AND ulg.id_estado_licencia_asignada = (SELECT id_estado_licencia_asignada FROM estado_licencia_asignada WHERE nombre_estado_licencia_asignada = 'Activa')
 GROUP BY lg.id_licencia_global, tlg.nombre_tipo_licencia_global,
          lg.cantidad_total_licencia_global, lg.fecha_fin_vigencia_licencia_global;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_equipos_desactualizados AS
SELECT e.id_equipo, e.serial, e.nombre_asignado,
       vso.version, vso.build, cvs.nombre_clasificacion_version_so AS clasificacion,
       eas.nombre_estado_actualizacion_so AS estado_actualizacion,
       u.cedula_usuario
  FROM equipos e
  LEFT JOIN versiones_sistema_operativo vso ON vso.id_version_so = e.id_version_so_actual
  LEFT JOIN clasificacion_version_so cvs    ON cvs.id_clasificacion_version_so = vso.id_clasificacion_version_so
  LEFT JOIN estado_actualizacion_so eas     ON eas.id_estado_actualizacion_so = e.id_estado_actualizacion_so
  LEFT JOIN usuarios u                      ON u.id_usuario = e.id_usuario
 WHERE e.deleted_at IS NULL
   AND (cvs.nombre_clasificacion_version_so IN ('Desactualizada','Obsoleta','No permitida')
        OR eas.nombre_estado_actualizacion_so = 'Desactualizado');

-- ---------------------------------------------------------------------
-- 3) Stored Procedure parametrizado — inmune a SQLi
-- ---------------------------------------------------------------------
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_buscar_usuario_por_cedula(IN p_cedula VARCHAR(20))
  COMMENT 'Búsqueda segura por cédula. Parámetros tipados — inmune a SQLi.'
  SQL SECURITY INVOKER
BEGIN
  -- Defense-in-depth: rechazar entradas que no respeten el formato
  IF p_cedula IS NULL OR p_cedula NOT REGEXP '^[0-9A-Z\\-]{4,20}$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cédula con formato inválido';
  END IF;

  SELECT id_usuario, cedula_usuario, primer_nombre_usuario, primer_apellido_usuario
    FROM usuarios
   WHERE cedula_usuario = p_cedula
     AND deleted_at IS NULL
   LIMIT 1;
END //

CREATE OR REPLACE PROCEDURE sp_asignar_licencia_global(
  IN p_id_usuario INT UNSIGNED,
  IN p_id_licencia_global INT UNSIGNED,
  IN p_id_equipo INT UNSIGNED
) COMMENT 'Asigna una licencia global controlando disponibilidad en una transacción.'
  SQL SECURITY INVOKER
BEGIN
  DECLARE v_total INT UNSIGNED;
  DECLARE v_asignadas INT UNSIGNED;
  DECLARE v_estado_activa INT UNSIGNED;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  SELECT id_estado_licencia_asignada INTO v_estado_activa
    FROM estado_licencia_asignada
   WHERE nombre_estado_licencia_asignada = 'Activa';

  SELECT cantidad_total_licencia_global INTO v_total
    FROM licencias_globales
   WHERE id_licencia_global = p_id_licencia_global
   FOR UPDATE;

  SELECT COUNT(*) INTO v_asignadas
    FROM usuario_licencias_global
   WHERE id_licencia_global = p_id_licencia_global
     AND id_estado_licencia_asignada = v_estado_activa;

  IF v_asignadas >= v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No hay licencias disponibles';
  END IF;

  INSERT INTO usuario_licencias_global
    (id_usuario, id_licencia_global, id_equipo, id_estado_licencia_asignada, fecha_asignacion_licencia_correo)
  VALUES
    (p_id_usuario, p_id_licencia_global, p_id_equipo, v_estado_activa, CURDATE());

  COMMIT;
END //

DELIMITER ;

-- ---------------------------------------------------------------------
-- 4) Triggers de auditoría — tablas sensibles
-- ---------------------------------------------------------------------
DELIMITER //

CREATE OR REPLACE TRIGGER trg_usuarios_audit_ins AFTER INSERT ON usuarios FOR EACH ROW
BEGIN
  INSERT INTO audit_log (db_user, table_name, action, row_pk, new_data)
  VALUES (CURRENT_USER(), 'usuarios', 'INSERT', NEW.id_usuario,
          JSON_OBJECT('cedula', NEW.cedula_usuario, 'estado', NEW.id_estado_usuario));
END //

CREATE OR REPLACE TRIGGER trg_usuarios_audit_upd AFTER UPDATE ON usuarios FOR EACH ROW
BEGIN
  INSERT INTO audit_log (db_user, table_name, action, row_pk, old_data, new_data)
  VALUES (CURRENT_USER(), 'usuarios', 'UPDATE', NEW.id_usuario,
          JSON_OBJECT('cedula', OLD.cedula_usuario, 'estado', OLD.id_estado_usuario),
          JSON_OBJECT('cedula', NEW.cedula_usuario, 'estado', NEW.id_estado_usuario));
END //

CREATE OR REPLACE TRIGGER trg_usuarios_audit_del AFTER DELETE ON usuarios FOR EACH ROW
BEGIN
  INSERT INTO audit_log (db_user, table_name, action, row_pk, old_data)
  VALUES (CURRENT_USER(), 'usuarios', 'DELETE', OLD.id_usuario,
          JSON_OBJECT('cedula', OLD.cedula_usuario));
END //

CREATE OR REPLACE TRIGGER trg_correos_audit_upd AFTER UPDATE ON correos FOR EACH ROW
BEGIN
  INSERT INTO audit_log (db_user, table_name, action, row_pk, old_data, new_data)
  VALUES (CURRENT_USER(), 'correos', 'UPDATE', NEW.id_correo,
          JSON_OBJECT('email', OLD.correo_institucional_usuario, 'estado', OLD.id_estado_correo),
          JSON_OBJECT('email', NEW.correo_institucional_usuario, 'estado', NEW.id_estado_correo));
END //

CREATE OR REPLACE TRIGGER trg_licencias_audit_ins AFTER INSERT ON usuario_licencias_global FOR EACH ROW
BEGIN
  INSERT INTO audit_log (db_user, table_name, action, row_pk, new_data)
  VALUES (CURRENT_USER(), 'usuario_licencias_global', 'INSERT', NEW.id_usuario_licencia_global,
          JSON_OBJECT('usuario', NEW.id_usuario, 'licencia', NEW.id_licencia_global, 'equipo', NEW.id_equipo));
END //

DELIMITER ;

-- ---------------------------------------------------------------------
-- 5) Permisos: el usuario inventario_app NO debe ver audit_log
-- ---------------------------------------------------------------------
REVOKE ALL PRIVILEGES ON inventario_ti.audit_log FROM 'inventario_app'@'%';
GRANT INSERT ON inventario_ti.audit_log TO 'inventario_app'@'%';  -- solo escritura via triggers
GRANT SELECT ON inventario_ti.audit_log TO 'inventario_audit'@'%';
FLUSH PRIVILEGES;
