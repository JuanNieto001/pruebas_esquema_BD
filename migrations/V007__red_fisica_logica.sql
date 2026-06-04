-- =====================================================================
-- V007 — Red física y lógica (7 tablas)
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

CREATE TABLE IF NOT EXISTS racks (
  id_rack              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_ubicacion         INT UNSIGNED NULL,
  numero_rack          VARCHAR(50)  NOT NULL,
  piso_rack_ubicacion  VARCHAR(50)  NULL,
  numero_puertos_rack  INT UNSIGNED NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_rack),
  UNIQUE KEY uq_racks_ubic_num (id_ubicacion, numero_rack)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS switches (
  id_switch              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_rack                INT UNSIGNED NULL,
  numero_switch          VARCHAR(50)  NULL,
  referencia_switch      VARCHAR(100) NULL,
  fpoe_switch            TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  numero_puertos_switch  INT UNSIGNED NULL,
  serial_switch          VARCHAR(100) NULL,
  ip_switch              VARCHAR(45)  NULL,
  marca_switch           VARCHAR(50)  NULL,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_switch),
  UNIQUE KEY uq_switches_serial (serial_switch),
  CONSTRAINT chk_switch_poe CHECK (fpoe_switch IN (0,1)),
  CONSTRAINT chk_switch_ip  CHECK (ip_switch IS NULL OR ip_switch REGEXP '^([0-9]{1,3}\\.){3}[0-9]{1,3}$' OR ip_switch REGEXP '^[0-9a-fA-F:]+$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS patch_panels (
  id_patch_panel          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_rack                 INT UNSIGNED NOT NULL,
  numero_patch_panel      VARCHAR(50)  NOT NULL,
  numero_puertos_patch_panel INT UNSIGNED NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_patch_panel),
  UNIQUE KEY uq_pp_rack_num (id_rack, numero_patch_panel)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS puertos_patch_panel (
  id_puerto_patch_panel     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_patch_panel            INT UNSIGNED NOT NULL,
  numero_puerto_patch_panel VARCHAR(50)  NOT NULL,
  created_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_puerto_patch_panel),
  UNIQUE KEY uq_ppp_pp_num (id_patch_panel, numero_puerto_patch_panel)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tipo_vlans (
  id_vlan      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numero_vlan  SMALLINT UNSIGNED NOT NULL,
  nombre_vlan  VARCHAR(100) NULL,
  tipo_vlan    VARCHAR(20)  NULL,
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_vlan),
  UNIQUE KEY uq_vlan_num (numero_vlan),
  CONSTRAINT chk_vlan_rango CHECK (numero_vlan BETWEEN 1 AND 4094),
  CONSTRAINT chk_vlan_tipo  CHECK (tipo_vlan IS NULL OR tipo_vlan IN ('nativa','current','default'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS puertos_switch (
  id_puerto             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_switch             INT UNSIGNED NOT NULL,
  numero_puerto_switch  VARCHAR(50)  NOT NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_puerto),
  UNIQUE KEY uq_psw_switch_num (id_switch, numero_puerto_switch)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS conexiones (
  id_conexion        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo          INT UNSIGNED NOT NULL,
  id_puerto          INT UNSIGNED NULL,
  id_mac_equipo      INT UNSIGNED NULL,
  id_vlan            INT UNSIGNED NULL,
  fecha_conexion     DATETIME     NULL,
  id_estado_conexion INT UNSIGNED NOT NULL,
  created_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_conexion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
