-- =====================================================================
-- V004 — Seguridad / Antivirus (4 tablas)
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

CREATE TABLE IF NOT EXISTS antivirus (
  id_antivirus           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_antivirus       VARCHAR(100) NOT NULL,
  fabricante_antivirus   VARCHAR(100) NULL,
  descripcion_antivirus  VARCHAR(255) NULL,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_antivirus),
  UNIQUE KEY uq_antivirus_nombre (nombre_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tipo_origen_antivirus (
  id_tipo_origen_antivirus       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_origen_antivirus   VARCHAR(50)  NOT NULL,
  descripcion_tipo_origen_antivirus VARCHAR(255) NULL,
  created_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_origen_antivirus),
  UNIQUE KEY uq_origen_av_nombre (nombre_tipo_origen_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS antivirus_equipo (
  id_antivirus_equipo        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo                  INT UNSIGNED NOT NULL,
  id_antivirus               INT UNSIGNED NOT NULL,
  id_tipo_origen_antivirus   INT UNSIGNED NULL,
  version_antivirus          VARCHAR(50)  NULL,
  vigencia_meses             INT UNSIGNED NULL,
  id_estado_agente           INT UNSIGNED NULL,
  id_estado_control          INT UNSIGNED NULL,
  id_estado_proteccion       INT UNSIGNED NULL,
  fecha_revision_antivirus   DATETIME     NULL,
  created_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_antivirus_equipo),
  UNIQUE KEY uq_av_equipo (id_equipo, id_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS validacion_antivirus (
  id_validacion_antivirus  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_antivirus_equipo      INT UNSIGNED NOT NULL,
  id_resultado_version     INT UNSIGNED NULL,
  id_resultado_agentes     INT UNSIGNED NULL,
  id_resultado_control     INT UNSIGNED NULL,
  id_resultado_proteccion  INT UNSIGNED NULL,
  fecha_validacion_antivirus DATETIME   NOT NULL,
  created_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_validacion_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
