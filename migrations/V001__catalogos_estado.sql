-- =====================================================================
-- V001 — Catálogos de estado y control (10 tablas)
-- =====================================================================
-- Crea los catálogos base. Sin FKs entre sí. Idempotente con CREATE TABLE IF NOT EXISTS.
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

CREATE TABLE IF NOT EXISTS estado_usuario (
  id_estado_usuario     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_usuario VARCHAR(50)  NOT NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_usuario),
  UNIQUE KEY uq_estado_usuario_nombre (nombre_estado_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_correo (
  id_estado_correo     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_correo VARCHAR(50)  NOT NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_correo),
  UNIQUE KEY uq_estado_correo_nombre (nombre_estado_correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_alerta (
  id_estado_alerta     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_alerta VARCHAR(50)  NOT NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_alerta),
  UNIQUE KEY uq_estado_alerta_nombre (nombre_estado_alerta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_acceso_red (
  id_estado_acceso_red     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_acceso_red VARCHAR(50)  NOT NULL,
  created_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_acceso_red),
  UNIQUE KEY uq_estado_acceso_red_nombre (nombre_estado_acceso_red)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_cuenta_fileserver (
  id_estado_cuenta_fileserver     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_cuenta_fileserver VARCHAR(50)  NOT NULL,
  created_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_cuenta_fileserver),
  UNIQUE KEY uq_estado_cuenta_fs_nombre (nombre_estado_cuenta_fileserver)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_licencia_asignada (
  id_estado_licencia_asignada     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_licencia_asignada VARCHAR(50)  NOT NULL,
  created_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_licencia_asignada),
  UNIQUE KEY uq_estado_lic_asig_nombre (nombre_estado_licencia_asignada)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS resultado_revision (
  id_resultado_revision     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_resultado_revision VARCHAR(50)  NOT NULL,
  created_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_resultado_revision),
  UNIQUE KEY uq_resultado_revision_nombre (nombre_resultado_revision)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_actualizacion_so (
  id_estado_actualizacion_so     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_actualizacion_so VARCHAR(50)  NOT NULL,
  created_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_actualizacion_so),
  UNIQUE KEY uq_estado_act_so_nombre (nombre_estado_actualizacion_so)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS clasificacion_version_so (
  id_clasificacion_version_so     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_clasificacion_version_so VARCHAR(50)  NOT NULL,
  created_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_clasificacion_version_so),
  UNIQUE KEY uq_clasif_version_so_nombre (nombre_clasificacion_version_so)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_conexion (
  id_estado_conexion     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_conexion VARCHAR(50)  NOT NULL,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_conexion),
  UNIQUE KEY uq_estado_conexion_nombre (nombre_estado_conexion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
