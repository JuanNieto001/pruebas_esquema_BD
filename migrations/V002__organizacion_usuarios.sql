-- =====================================================================
-- V002 — Organización y usuarios (10 tablas)
-- =====================================================================
-- Depende de V001. FKs reales se aplican en V200.
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

CREATE TABLE IF NOT EXISTS secretarias (
  id_secretaria     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_secretaria VARCHAR(100) NOT NULL,
  created_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at        DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_secretaria),
  UNIQUE KEY uq_secretarias_nombre (nombre_secretaria)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS unidades (
  id_unidad     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_secretaria INT UNSIGNED NOT NULL,
  nombre_unidad VARCHAR(100) NOT NULL,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at    DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_unidad),
  UNIQUE KEY uq_unidades_secretaria_nombre (id_secretaria, nombre_unidad)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS ubicaciones (
  id_ubicacion        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_unidad           INT UNSIGNED NOT NULL,
  edificio_ubicacion  VARCHAR(100) NULL,
  piso_ubicacion      VARCHAR(50)  NULL,
  oficina_ubicacion   VARCHAR(100) NULL,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at          DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_ubicacion),
  UNIQUE KEY uq_ubicaciones_full (id_unidad, edificio_ubicacion, piso_ubicacion, oficina_ubicacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tipo_vinculacion (
  id_tipo_vinculacion     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_vinculacion VARCHAR(50)  NOT NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_vinculacion),
  UNIQUE KEY uq_tipo_vinculacion_nombre (nombre_tipo_vinculacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS usuarios (
  id_usuario              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  cedula_usuario          VARCHAR(20)  NOT NULL,
  primer_nombre_usuario   VARCHAR(50)  NOT NULL,
  segundo_nombre_usuario  VARCHAR(50)  NULL,
  primer_apellido_usuario VARCHAR(50)  NOT NULL,
  segundo_apellido_usuario VARCHAR(50) NULL,
  id_unidad               INT UNSIGNED NOT NULL,
  id_tipo_vinculacion     INT UNSIGNED NOT NULL,
  id_estado_usuario       INT UNSIGNED NOT NULL,
  fecha_ingreso_usuario   DATE         NULL,
  fecha_retiro_usuario    DATE         NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at              DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY uq_usuarios_cedula (cedula_usuario),
  CONSTRAINT chk_usuarios_cedula CHECK (cedula_usuario REGEXP '^[0-9A-Z\\-]{4,20}$'),
  CONSTRAINT chk_usuarios_fechas CHECK (fecha_retiro_usuario IS NULL OR fecha_retiro_usuario >= fecha_ingreso_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS contratos_usuario (
  id_contrato_usuario                          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario_contratista                       INT UNSIGNED NOT NULL,
  id_usuario_supervisor                        INT UNSIGNED NOT NULL,
  numero_contrato_usuario                      VARCHAR(100) NULL,
  fecha_inicio_contrato_usuario                DATE         NOT NULL,
  fecha_fin_contrato_usuario                   DATE         NOT NULL,
  fecha_terminacion_real_contrato_usuario      DATE         NULL,
  dias_anticipacion_alerta_contrato_usuario    INT UNSIGNED NOT NULL DEFAULT 30,
  created_at                                   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                                   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at                                   DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_contrato_usuario),
  UNIQUE KEY uq_contratos_usuario_contratista_num (id_usuario_contratista, numero_contrato_usuario),
  CONSTRAINT chk_contratos_fechas CHECK (fecha_fin_contrato_usuario >= fecha_inicio_contrato_usuario),
  CONSTRAINT chk_contratos_supervisor_distinto CHECK (id_usuario_supervisor <> id_usuario_contratista)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS alertas_contrato (
  id_alerta_contrato     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_contrato_usuario    INT UNSIGNED NOT NULL,
  id_usuario_supervisor  INT UNSIGNED NOT NULL,
  fecha_generacion_alerta DATE        NOT NULL,
  fecha_envio_alerta     DATETIME     NULL,
  dias_para_vencimiento  INT          NULL,
  id_estado_alerta       INT UNSIGNED NOT NULL,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_alerta_contrato)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS usuarios_salida_temporal (
  id_salida_temporal                            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario                                    INT UNSIGNED NOT NULL,
  cedula_usuario_salida_temporal                VARCHAR(20)  NOT NULL,
  primer_nombre_usuario_salida_temporal         VARCHAR(50)  NOT NULL,
  segundo_nombre_usuario_salida_temporal        VARCHAR(50)  NULL,
  primer_apellido_usuario_salida_temporal       VARCHAR(50)  NOT NULL,
  segundo_apellido_usuario_salida_temporal      VARCHAR(50)  NULL,
  nombre_secretaria_salida_temporal             VARCHAR(100) NULL,
  nombre_unidad_salida_temporal                 VARCHAR(100) NULL,
  nombre_tipo_vinculacion_salida_temporal       VARCHAR(50)  NULL,
  correo_institucional_salida_temporal          VARCHAR(150) NULL,
  fecha_salida_temporal                         DATE         NOT NULL,
  fecha_eliminacion_programada_salida_temporal  DATE         NOT NULL,
  motivo_salida_temporal                        VARCHAR(255) NULL,
  created_at                                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_salida_temporal),
  UNIQUE KEY uq_salida_temporal_usuario (id_usuario),
  CONSTRAINT chk_salida_temporal_correo CHECK (correo_institucional_salida_temporal IS NULL OR correo_institucional_salida_temporal LIKE '%_@_%._%')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS usuarios_eliminados (
  id_usuario_eliminado                          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_salida_temporal                            INT UNSIGNED NOT NULL,
  cedula_usuario_eliminado                      VARCHAR(20)  NOT NULL,
  primer_nombre_usuario_eliminado               VARCHAR(50)  NOT NULL,
  segundo_nombre_usuario_eliminado              VARCHAR(50)  NULL,
  primer_apellido_usuario_eliminado             VARCHAR(50)  NOT NULL,
  segundo_apellido_usuario_eliminado            VARCHAR(50)  NULL,
  nombre_secretaria_usuario_eliminado           VARCHAR(100) NULL,
  nombre_unidad_usuario_eliminado               VARCHAR(100) NULL,
  nombre_tipo_vinculacion_usuario_eliminado     VARCHAR(50)  NULL,
  correo_institucional_usuario_eliminado        VARCHAR(150) NULL,
  fecha_salida_usuario_eliminado                DATE         NULL,
  fecha_eliminado_usuario_eliminado             DATE         NOT NULL,
  fecha_reactivacion_maxima_usuario_eliminado   DATE         NULL,
  created_at                                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario_eliminado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS usuarios_eliminados_contratos (
  id_usuario_eliminado_contrato                       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario_eliminado                                INT UNSIGNED NOT NULL,
  numero_contrato_usuario_eliminado                   VARCHAR(100) NULL,
  fecha_inicio_contrato_usuario_eliminado             DATE         NOT NULL,
  fecha_fin_contrato_usuario_eliminado                DATE         NOT NULL,
  fecha_terminacion_real_contrato_usuario_eliminado   DATE         NULL,
  nombre_supervisor_contrato_usuario_eliminado        VARCHAR(150) NULL,
  correo_supervisor_contrato_usuario_eliminado        VARCHAR(150) NULL,
  created_at                                          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario_eliminado_contrato),
  CONSTRAINT chk_elim_contrato_fechas CHECK (fecha_fin_contrato_usuario_eliminado >= fecha_inicio_contrato_usuario_eliminado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
