-- =====================================================================
-- V006 — WiFi / VPN (3 tablas)
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

CREATE TABLE IF NOT EXISTS grupo_wifi_vpn (
  id_grupo_wifi_vpn          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_grupo_wifi_vpn      VARCHAR(50)  NOT NULL,
  descripcion_grupo_wifi_vpn TEXT         NULL,
  created_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_grupo_wifi_vpn),
  UNIQUE KEY uq_grupo_wv_nombre (nombre_grupo_wifi_vpn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS usuarios_wifi_vpn (
  id_usuario_wifi_vpn          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario                   INT UNSIGNED NOT NULL,
  id_grupo_wifi_vpn            INT UNSIGNED NOT NULL,
  usuario_wifi_vpn             VARCHAR(100) NOT NULL,
  tipo_usuario_wifi_vpn        VARCHAR(20)  NOT NULL,
  id_estado_acceso_red         INT UNSIGNED NOT NULL,
  fecha_creacion_usuario_wifi_vpn DATE      NULL,
  created_at                   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at                   DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_usuario_wifi_vpn),
  UNIQUE KEY uq_user_wv_nombre (usuario_wifi_vpn),
  UNIQUE KEY uq_user_wv_combinacion (id_usuario, id_grupo_wifi_vpn, tipo_usuario_wifi_vpn),
  CONSTRAINT chk_user_wv_tipo CHECK (tipo_usuario_wifi_vpn IN ('WIFI','VPN'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS acceso_red (
  id_acceso_red             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario_wifi_vpn       INT UNSIGNED NOT NULL,
  id_equipo                 INT UNSIGNED NULL,
  id_mac_equipo             INT UNSIGNED NULL,
  fecha_registro_acceso_red DATETIME     NULL,
  id_estado_acceso_red      INT UNSIGNED NOT NULL,
  created_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_acceso_red)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
