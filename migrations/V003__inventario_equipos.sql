-- =====================================================================
-- V003 — Inventario de equipos (11 tablas)
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

CREATE TABLE IF NOT EXISTS tipo_dispositivo (
  id_tipo_dispositivo     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_dispositivo VARCHAR(100) NOT NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_dispositivo),
  UNIQUE KEY uq_tipo_dispositivo_nombre (nombre_tipo_dispositivo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tipo_propiedad (
  id_tipo_propiedad     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_propiedad VARCHAR(100) NOT NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_propiedad),
  UNIQUE KEY uq_tipo_propiedad_nombre (nombre_tipo_propiedad)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS estado_equipo (
  id_estado_equipo     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_equipo VARCHAR(100) NOT NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_equipo),
  UNIQUE KEY uq_estado_equipo_nombre (nombre_estado_equipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sistemas_operativos (
  id_so                   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_sistema_operativo VARCHAR(100) NOT NULL,
  fabricante              VARCHAR(100) NULL,
  edicion                 VARCHAR(100) NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_so),
  UNIQUE KEY uq_so_full (nombre_sistema_operativo, fabricante, edicion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS versiones_sistema_operativo (
  id_version_so               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_so                       INT UNSIGNED NOT NULL,
  version                     VARCHAR(50)  NOT NULL,
  build                       VARCHAR(50)  NULL,
  fecha_lanzamiento           DATE         NULL,
  fecha_fin_soporte           DATE         NULL,
  id_clasificacion_version_so INT UNSIGNED NOT NULL,
  created_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_version_so),
  UNIQUE KEY uq_version_so (id_so, version, build),
  CONSTRAINT chk_version_so_soporte CHECK (fecha_fin_soporte IS NULL OR fecha_lanzamiento IS NULL OR fecha_fin_soporte >= fecha_lanzamiento)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS equipos (
  id_equipo                  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  serial                     VARCHAR(50)  NOT NULL,
  nombre_asignado            VARCHAR(100) NULL,
  id_usuario                 INT UNSIGNED NULL,
  id_tipo_dispositivo        INT UNSIGNED NOT NULL,
  id_tipo_propiedad          INT UNSIGNED NOT NULL,
  id_version_so_actual       INT UNSIGNED NULL,
  id_estado_equipo           INT UNSIGNED NULL,
  id_ubicacion               INT UNSIGNED NULL,
  fecha_ultima_revision_so   DATETIME     NULL,
  id_estado_actualizacion_so INT UNSIGNED NULL,
  created_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at                 DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_equipo),
  UNIQUE KEY uq_equipos_serial (serial)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS revisiones_so_equipo (
  id_revision_so             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo                  INT UNSIGNED NOT NULL,
  id_version_so_detectada    INT UNSIGNED NOT NULL,
  id_estado_actualizacion_so INT UNSIGNED NOT NULL,
  fecha_revision_so          DATETIME     NOT NULL,
  fuente_revision            VARCHAR(100) NULL,
  created_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_revision_so)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS datos_internos_equipo (
  id_datos                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo               INT UNSIGNED NOT NULL,
  procesador_equipo       VARCHAR(100) NULL,
  velocidad_cpu_equipo    DECIMAL(5,2) NULL,
  nucleos_cpu_equipo      TINYINT UNSIGNED NULL,
  hilos_cpu_equipo        TINYINT UNSIGNED NULL,
  ram_total_gb_equipo     SMALLINT UNSIGNED NULL,
  tipo_ram_equipo         VARCHAR(20)  NULL,
  tipo_disco_equipo       VARCHAR(20)  NULL,
  capacidad_disco_gb_equipo INT UNSIGNED NULL,
  gpu_equipo              VARCHAR(100) NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_datos),
  UNIQUE KEY uq_datos_internos_equipo (id_equipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS mac_equipos (
  id_mac_equipo       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo           INT UNSIGNED NOT NULL,
  mac_wifi_equipo     CHAR(17)     NULL,
  mac_ethernet_equipo CHAR(17)     NULL,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_mac_equipo),
  UNIQUE KEY uq_mac_equipo_equipo (id_equipo),
  UNIQUE KEY uq_mac_wifi (mac_wifi_equipo),
  UNIQUE KEY uq_mac_ethernet (mac_ethernet_equipo),
  CONSTRAINT chk_mac_wifi_formato     CHECK (mac_wifi_equipo     IS NULL OR mac_wifi_equipo     REGEXP '^([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}$'),
  CONSTRAINT chk_mac_ethernet_formato CHECK (mac_ethernet_equipo IS NULL OR mac_ethernet_equipo REGEXP '^([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}$'),
  CONSTRAINT chk_mac_al_menos_una     CHECK (mac_wifi_equipo IS NOT NULL OR mac_ethernet_equipo IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS evaluaciones_equipo (
  id_evaluacion         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo             INT UNSIGNED NOT NULL,
  fecha_evaluacion      DATETIME     NOT NULL,
  id_resultado_cpu      INT UNSIGNED NULL,
  id_resultado_ram      INT UNSIGNED NULL,
  id_resultado_disco    INT UNSIGNED NULL,
  id_resultado_temperatura INT UNSIGNED NULL,
  id_estado_equipo      INT UNSIGNED NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_evaluacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS soporte (
  id_soporte          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo           INT UNSIGNED NOT NULL,
  id_usuario_tecnico  INT UNSIGNED NOT NULL,
  fecha_soporte       DATETIME     NOT NULL,
  tipo_soporte        VARCHAR(100) NULL,
  descripcion_soporte TEXT         NULL,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_soporte)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
