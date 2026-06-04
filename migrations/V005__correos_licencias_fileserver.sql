-- =====================================================================
-- V005 — Correos, licencias y FileServer (7 tablas)
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

CREATE TABLE IF NOT EXISTS correos (
  id_correo                    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario                   INT UNSIGNED NOT NULL,
  correo_institucional_usuario VARCHAR(150) NOT NULL,
  id_estado_correo             INT UNSIGNED NOT NULL,
  fecha_suspension_correo      DATE         NULL,
  created_at                   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at                   DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_correo),
  UNIQUE KEY uq_correos_usuario (id_usuario),
  UNIQUE KEY uq_correos_email (correo_institucional_usuario),
  CONSTRAINT chk_correo_formato CHECK (correo_institucional_usuario LIKE '%_@_%._%')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tipo_licencia_correo (
  id_tipo_licencia_correo       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_licencia_correo   VARCHAR(100) NOT NULL,
  descripcion_tipo_licencia_correo VARCHAR(255) NULL,
  created_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_licencia_correo),
  UNIQUE KEY uq_tipo_lic_correo_nombre (nombre_tipo_licencia_correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS correo_licencias (
  id_correo_licencia              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_correo                       INT UNSIGNED NOT NULL,
  id_tipo_licencia_correo         INT UNSIGNED NOT NULL,
  fecha_asignacion_licencia_correo DATE        NULL,
  fecha_expiracion_licencia_correo DATE        NULL,
  id_estado_licencia_asignada     INT UNSIGNED NOT NULL,
  created_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_correo_licencia),
  UNIQUE KEY uq_correo_licencia (id_correo, id_tipo_licencia_correo),
  CONSTRAINT chk_correo_lic_fechas CHECK (fecha_expiracion_licencia_correo IS NULL OR fecha_asignacion_licencia_correo IS NULL OR fecha_expiracion_licencia_correo >= fecha_asignacion_licencia_correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tipo_licencia_global (
  id_tipo_licencia_global       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_licencia_global   VARCHAR(100) NOT NULL,
  fabricante_licencia_global    VARCHAR(100) NULL,
  categoria_licencia_global     VARCHAR(100) NULL,
  descripcion_tipo_licencia_global VARCHAR(255) NULL,
  created_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_licencia_global),
  UNIQUE KEY uq_tipo_lic_global_nombre (nombre_tipo_licencia_global)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS licencias_globales (
  id_licencia_global                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_tipo_licencia_global           INT UNSIGNED NOT NULL,
  cantidad_total_licencia_global    INT UNSIGNED NOT NULL,
  fecha_inicio_vigencia_licencia_global DATE NULL,
  fecha_fin_vigencia_licencia_global    DATE NULL,
  created_at                        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_licencia_global),
  CONSTRAINT chk_lic_global_fechas CHECK (fecha_fin_vigencia_licencia_global IS NULL OR fecha_inicio_vigencia_licencia_global IS NULL OR fecha_fin_vigencia_licencia_global >= fecha_inicio_vigencia_licencia_global)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS usuario_licencias_global (
  id_usuario_licencia_global     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario                     INT UNSIGNED NOT NULL,
  id_licencia_global             INT UNSIGNED NOT NULL,
  id_equipo                      INT UNSIGNED NULL,
  codigo_licencia_global_asignada VARCHAR(150) NULL,
  fecha_asignacion_licencia_correo DATE NULL,
  fecha_expiracion_licencia_correo DATE NULL,
  id_estado_licencia_asignada    INT UNSIGNED NOT NULL,
  created_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario_licencia_global),
  UNIQUE KEY uq_usuario_lic_global (id_usuario, id_licencia_global, id_equipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cuentas_fileserver (
  id_cuenta_fs                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario                  INT UNSIGNED NOT NULL,
  usuario_fileserver          VARCHAR(100) NOT NULL,
  id_estado_cuenta_fileserver INT UNSIGNED NOT NULL,
  created_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at                  DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_cuenta_fs),
  UNIQUE KEY uq_fs_usuario_fs (usuario_fileserver)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
