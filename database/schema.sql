-- =====================================================================
-- schema.sql — Inventario TI · DDL canónico (MariaDB 11.x)
-- =====================================================================
-- Este archivo contiene TODO el esquema ejecutable en un solo paso.
-- Equivalente a aplicar V001..V400 en orden.
-- Engine: InnoDB · Charset: utf8mb4 · Collation: utf8mb4_unicode_ci
-- =====================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

USE inventario_ti;

-- =====================================================================
-- 0. CATÁLOGOS DE ESTADO Y CONTROL
-- =====================================================================

CREATE TABLE estado_usuario (
  id_estado_usuario     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_usuario VARCHAR(50)  NOT NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_usuario),
  UNIQUE KEY uq_estado_usuario_nombre (nombre_estado_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado administrativo del usuario.';

CREATE TABLE estado_correo (
  id_estado_correo     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_correo VARCHAR(50)  NOT NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_correo),
  UNIQUE KEY uq_estado_correo_nombre (nombre_estado_correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado del correo institucional.';

CREATE TABLE estado_alerta (
  id_estado_alerta     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_alerta VARCHAR(50)  NOT NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_alerta),
  UNIQUE KEY uq_estado_alerta_nombre (nombre_estado_alerta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado de gestión de alertas contractuales.';

CREATE TABLE estado_acceso_red (
  id_estado_acceso_red     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_acceso_red VARCHAR(50)  NOT NULL,
  created_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_acceso_red),
  UNIQUE KEY uq_estado_acceso_red_nombre (nombre_estado_acceso_red)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado de accesos WiFi/VPN.';

CREATE TABLE estado_cuenta_fileserver (
  id_estado_cuenta_fileserver     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_cuenta_fileserver VARCHAR(50)  NOT NULL,
  created_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_cuenta_fileserver),
  UNIQUE KEY uq_estado_cuenta_fs_nombre (nombre_estado_cuenta_fileserver)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado cuentas FileServer.';

CREATE TABLE estado_licencia_asignada (
  id_estado_licencia_asignada     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_licencia_asignada VARCHAR(50)  NOT NULL,
  created_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_licencia_asignada),
  UNIQUE KEY uq_estado_lic_asig_nombre (nombre_estado_licencia_asignada)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado de licencia asignada (correo y global).';

CREATE TABLE resultado_revision (
  id_resultado_revision     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_resultado_revision VARCHAR(50)  NOT NULL,
  created_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_resultado_revision),
  UNIQUE KEY uq_resultado_revision_nombre (nombre_resultado_revision)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: resultado de revisiones técnicas (Cumple/No cumple/Pendiente...).';

CREATE TABLE estado_actualizacion_so (
  id_estado_actualizacion_so     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_actualizacion_so VARCHAR(50)  NOT NULL,
  created_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_actualizacion_so),
  UNIQUE KEY uq_estado_act_so_nombre (nombre_estado_actualizacion_so)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado de actualización del SO.';

CREATE TABLE clasificacion_version_so (
  id_clasificacion_version_so     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_clasificacion_version_so VARCHAR(50)  NOT NULL,
  created_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_clasificacion_version_so),
  UNIQUE KEY uq_clasif_version_so_nombre (nombre_clasificacion_version_so)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: clasificación de versión de SO.';

CREATE TABLE estado_conexion (
  id_estado_conexion     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_conexion VARCHAR(50)  NOT NULL,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_conexion),
  UNIQUE KEY uq_estado_conexion_nombre (nombre_estado_conexion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado de conexión física/lógica.';

-- =====================================================================
-- 1. ORGANIZACIÓN Y USUARIOS
-- =====================================================================

CREATE TABLE secretarias (
  id_secretaria     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_secretaria VARCHAR(100) NOT NULL,
  created_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at        DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_secretaria),
  UNIQUE KEY uq_secretarias_nombre (nombre_secretaria)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Secretarías de la Gobernación.';

CREATE TABLE unidades (
  id_unidad     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_secretaria INT UNSIGNED NOT NULL,
  nombre_unidad VARCHAR(100) NOT NULL,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at    DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_unidad),
  UNIQUE KEY uq_unidades_secretaria_nombre (id_secretaria, nombre_unidad),
  KEY idx_unidades_secretaria (id_secretaria)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Unidades internas asociadas a una secretaría.';

CREATE TABLE ubicaciones (
  id_ubicacion        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_unidad           INT UNSIGNED NOT NULL,
  edificio_ubicacion  VARCHAR(100) NULL,
  piso_ubicacion      VARCHAR(50)  NULL,
  oficina_ubicacion   VARCHAR(100) NULL,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at          DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_ubicacion),
  UNIQUE KEY uq_ubicaciones_full (id_unidad, edificio_ubicacion, piso_ubicacion, oficina_ubicacion),
  KEY idx_ubicaciones_unidad (id_unidad)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Ubicaciones físicas (edificio/piso/oficina).';

CREATE TABLE tipo_vinculacion (
  id_tipo_vinculacion     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_vinculacion VARCHAR(50)  NOT NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_vinculacion),
  UNIQUE KEY uq_tipo_vinculacion_nombre (nombre_tipo_vinculacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: tipo de vinculación del usuario.';

CREATE TABLE usuarios (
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
  KEY idx_usuarios_unidad (id_unidad),
  KEY idx_usuarios_tipo_vinculacion (id_tipo_vinculacion),
  KEY idx_usuarios_estado (id_estado_usuario),
  KEY idx_usuarios_apellidos (primer_apellido_usuario, segundo_apellido_usuario),
  CONSTRAINT chk_usuarios_cedula CHECK (cedula_usuario REGEXP '^[0-9A-Z\\-]{4,20}$'),
  CONSTRAINT chk_usuarios_fechas CHECK (fecha_retiro_usuario IS NULL OR fecha_retiro_usuario >= fecha_ingreso_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Tabla central de usuarios. Cédula validada con CHECK.';

CREATE TABLE contratos_usuario (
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
  KEY idx_contratos_supervisor (id_usuario_supervisor),
  KEY idx_contratos_fechas (fecha_inicio_contrato_usuario, fecha_fin_contrato_usuario),
  CONSTRAINT chk_contratos_fechas CHECK (fecha_fin_contrato_usuario >= fecha_inicio_contrato_usuario)
  -- NOTA: La validación "supervisor != contratista" se hace con un trigger
  -- al final del schema (MariaDB 10.6 no permite ALTER ADD FK cuando hay
  -- CHECK que referencia múltiples columnas de la misma tabla).
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Contratos de usuarios contratistas con su supervisor.';

CREATE TABLE alertas_contrato (
  id_alerta_contrato     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_contrato_usuario    INT UNSIGNED NOT NULL,
  id_usuario_supervisor  INT UNSIGNED NOT NULL,
  fecha_generacion_alerta DATE        NOT NULL,
  fecha_envio_alerta     DATETIME     NULL,
  dias_para_vencimiento  INT          NULL,
  id_estado_alerta       INT UNSIGNED NOT NULL,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_alerta_contrato),
  KEY idx_alertas_contrato (id_contrato_usuario),
  KEY idx_alertas_supervisor (id_usuario_supervisor),
  KEY idx_alertas_estado (id_estado_alerta),
  KEY idx_alertas_fecha_gen (fecha_generacion_alerta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Historial de alertas de vencimiento contractual.';

CREATE TABLE usuarios_salida_temporal (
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
  KEY idx_salida_temporal_cedula (cedula_usuario_salida_temporal),
  KEY idx_salida_temporal_fecha_elim (fecha_eliminacion_programada_salida_temporal),
  CONSTRAINT chk_salida_temporal_correo CHECK (correo_institucional_salida_temporal IS NULL OR correo_institucional_salida_temporal LIKE '%_@_%._%')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Estado temporal con snapshot antes de eliminación definitiva.';

CREATE TABLE usuarios_eliminados (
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
  PRIMARY KEY (id_usuario_eliminado),
  KEY idx_eliminados_salida_temporal (id_salida_temporal),
  KEY idx_eliminados_cedula (cedula_usuario_eliminado),
  KEY idx_eliminados_fecha_elim (fecha_eliminado_usuario_eliminado),
  KEY idx_eliminados_reactiv (fecha_reactivacion_maxima_usuario_eliminado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Histórico de usuarios eliminados (snapshot).';

CREATE TABLE usuarios_eliminados_contratos (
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
  KEY idx_elim_contrato_usuario (id_usuario_eliminado),
  KEY idx_elim_contrato_fechas (fecha_inicio_contrato_usuario_eliminado, fecha_fin_contrato_usuario_eliminado),
  CONSTRAINT chk_elim_contrato_fechas CHECK (fecha_fin_contrato_usuario_eliminado >= fecha_inicio_contrato_usuario_eliminado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Contratos históricos de usuarios eliminados (periodos no consecutivos).';

-- =====================================================================
-- 2. INVENTARIO DE EQUIPOS
-- =====================================================================

CREATE TABLE tipo_dispositivo (
  id_tipo_dispositivo     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_dispositivo VARCHAR(100) NOT NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_dispositivo),
  UNIQUE KEY uq_tipo_dispositivo_nombre (nombre_tipo_dispositivo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: tipo de dispositivo (Portátil, Escritorio, Impresora...).';

CREATE TABLE tipo_propiedad (
  id_tipo_propiedad     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_propiedad VARCHAR(100) NOT NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_propiedad),
  UNIQUE KEY uq_tipo_propiedad_nombre (nombre_tipo_propiedad)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: propiedad del equipo (Institucional, Personal...).';

CREATE TABLE estado_equipo (
  id_estado_equipo     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estado_equipo VARCHAR(100) NOT NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_estado_equipo),
  UNIQUE KEY uq_estado_equipo_nombre (nombre_estado_equipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: estado físico/técnico del equipo.';

CREATE TABLE sistemas_operativos (
  id_so                   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_sistema_operativo VARCHAR(100) NOT NULL,
  fabricante              VARCHAR(100) NULL,
  edicion                 VARCHAR(100) NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_so),
  UNIQUE KEY uq_so_full (nombre_sistema_operativo, fabricante, edicion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo de sistemas operativos base.';

CREATE TABLE versiones_sistema_operativo (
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
  KEY idx_version_so_clasif (id_clasificacion_version_so),
  CONSTRAINT chk_version_so_soporte CHECK (fecha_fin_soporte IS NULL OR fecha_lanzamiento IS NULL OR fecha_fin_soporte >= fecha_lanzamiento)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Versiones de SO con clasificación y soporte.';

CREATE TABLE equipos (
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
  UNIQUE KEY uq_equipos_serial (serial),
  KEY idx_equipos_usuario (id_usuario),
  KEY idx_equipos_tipo_dispositivo (id_tipo_dispositivo),
  KEY idx_equipos_tipo_propiedad (id_tipo_propiedad),
  KEY idx_equipos_version_so (id_version_so_actual),
  KEY idx_equipos_estado (id_estado_equipo),
  KEY idx_equipos_ubicacion (id_ubicacion),
  KEY idx_equipos_estado_act_so (id_estado_actualizacion_so),
  KEY idx_equipos_nombre_asignado (nombre_asignado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Tabla central del inventario de equipos.';

CREATE TABLE revisiones_so_equipo (
  id_revision_so             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo                  INT UNSIGNED NOT NULL,
  id_version_so_detectada    INT UNSIGNED NOT NULL,
  id_estado_actualizacion_so INT UNSIGNED NOT NULL,
  fecha_revision_so          DATETIME     NOT NULL,
  fuente_revision            VARCHAR(100) NULL,
  created_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_revision_so),
  KEY idx_revso_equipo_fecha (id_equipo, fecha_revision_so),
  KEY idx_revso_version (id_version_so_detectada),
  KEY idx_revso_estado_act (id_estado_actualizacion_so)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Historial de revisiones de SO por equipo.';

CREATE TABLE datos_internos_equipo (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Detalle técnico interno del equipo (1:1).';

CREATE TABLE mac_equipos (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='MAC WiFi y/o Ethernet por equipo (formato XX:XX:XX:XX:XX:XX).';

CREATE TABLE evaluaciones_equipo (
  id_evaluacion         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo             INT UNSIGNED NOT NULL,
  fecha_evaluacion      DATETIME     NOT NULL,
  id_resultado_cpu      INT UNSIGNED NULL,
  id_resultado_ram      INT UNSIGNED NULL,
  id_resultado_disco    INT UNSIGNED NULL,
  id_resultado_temperatura INT UNSIGNED NULL,
  id_estado_equipo      INT UNSIGNED NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_evaluacion),
  KEY idx_eval_equipo_fecha (id_equipo, fecha_evaluacion),
  KEY idx_eval_estado_equipo (id_estado_equipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Historial de evaluaciones técnicas de hardware.';

CREATE TABLE soporte (
  id_soporte          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo           INT UNSIGNED NOT NULL,
  id_usuario_tecnico  INT UNSIGNED NOT NULL,
  fecha_soporte       DATETIME     NOT NULL,
  tipo_soporte        VARCHAR(100) NULL,
  descripcion_soporte TEXT         NULL,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_soporte),
  KEY idx_soporte_equipo (id_equipo),
  KEY idx_soporte_tecnico (id_usuario_tecnico),
  KEY idx_soporte_fecha (fecha_soporte)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Historial de soportes técnicos.';

-- =====================================================================
-- 3. SEGURIDAD / ANTIVIRUS
-- =====================================================================

CREATE TABLE antivirus (
  id_antivirus           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_antivirus       VARCHAR(100) NOT NULL,
  fabricante_antivirus   VARCHAR(100) NULL,
  descripcion_antivirus  VARCHAR(255) NULL,
  created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_antivirus),
  UNIQUE KEY uq_antivirus_nombre (nombre_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo de productos antivirus.';

CREATE TABLE tipo_origen_antivirus (
  id_tipo_origen_antivirus       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_origen_antivirus   VARCHAR(50)  NOT NULL,
  descripcion_tipo_origen_antivirus VARCHAR(255) NULL,
  created_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_origen_antivirus),
  UNIQUE KEY uq_origen_av_nombre (nombre_tipo_origen_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: origen/responsabilidad del antivirus.';

CREATE TABLE antivirus_equipo (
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
  UNIQUE KEY uq_av_equipo (id_equipo, id_antivirus),
  KEY idx_av_equipo_av (id_antivirus),
  KEY idx_av_equipo_origen (id_tipo_origen_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Relación equipo-antivirus con estado y vigencia.';

CREATE TABLE validacion_antivirus (
  id_validacion_antivirus  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_antivirus_equipo      INT UNSIGNED NOT NULL,
  id_resultado_version     INT UNSIGNED NULL,
  id_resultado_agentes     INT UNSIGNED NULL,
  id_resultado_control     INT UNSIGNED NULL,
  id_resultado_proteccion  INT UNSIGNED NULL,
  fecha_validacion_antivirus DATETIME   NOT NULL,
  created_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_validacion_antivirus),
  KEY idx_val_av_equipo (id_antivirus_equipo),
  KEY idx_val_av_fecha (fecha_validacion_antivirus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Historial de validaciones de antivirus.';

-- =====================================================================
-- 4. CORREOS, LICENCIAS Y FILESERVER
-- =====================================================================

CREATE TABLE correos (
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
  KEY idx_correos_estado (id_estado_correo),
  CONSTRAINT chk_correo_formato CHECK (correo_institucional_usuario LIKE '%_@_%._%')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Correos institucionales (1:1 con usuario).';

CREATE TABLE tipo_licencia_correo (
  id_tipo_licencia_correo       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_licencia_correo   VARCHAR(100) NOT NULL,
  descripcion_tipo_licencia_correo VARCHAR(255) NULL,
  created_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_licencia_correo),
  UNIQUE KEY uq_tipo_lic_correo_nombre (nombre_tipo_licencia_correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: licencias asociadas al correo.';

CREATE TABLE correo_licencias (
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
  KEY idx_correo_lic_tipo (id_tipo_licencia_correo),
  KEY idx_correo_lic_estado (id_estado_licencia_asignada),
  CONSTRAINT chk_correo_lic_fechas CHECK (fecha_expiracion_licencia_correo IS NULL OR fecha_asignacion_licencia_correo IS NULL OR fecha_expiracion_licencia_correo >= fecha_asignacion_licencia_correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Asignaciones de licencias de correo.';

CREATE TABLE tipo_licencia_global (
  id_tipo_licencia_global       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_tipo_licencia_global   VARCHAR(100) NOT NULL,
  fabricante_licencia_global    VARCHAR(100) NULL,
  categoria_licencia_global     VARCHAR(100) NULL,
  descripcion_tipo_licencia_global VARCHAR(255) NULL,
  created_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_tipo_licencia_global),
  UNIQUE KEY uq_tipo_lic_global_nombre (nombre_tipo_licencia_global)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: licencias globales (AutoCAD, Adobe...).';

CREATE TABLE licencias_globales (
  id_licencia_global                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_tipo_licencia_global           INT UNSIGNED NOT NULL,
  cantidad_total_licencia_global    INT UNSIGNED NOT NULL,
  fecha_inicio_vigencia_licencia_global DATE NULL,
  fecha_fin_vigencia_licencia_global    DATE NULL,
  created_at                        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_licencia_global),
  KEY idx_lic_globales_tipo (id_tipo_licencia_global),
  CONSTRAINT chk_lic_global_fechas CHECK (fecha_fin_vigencia_licencia_global IS NULL OR fecha_inicio_vigencia_licencia_global IS NULL OR fecha_fin_vigencia_licencia_global >= fecha_inicio_vigencia_licencia_global)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Bolsa/paquete de licencias globales.';

CREATE TABLE usuario_licencias_global (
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
  UNIQUE KEY uq_usuario_lic_global (id_usuario, id_licencia_global, id_equipo),
  KEY idx_user_lic_global_lic (id_licencia_global),
  KEY idx_user_lic_global_equipo (id_equipo),
  KEY idx_user_lic_global_estado (id_estado_licencia_asignada)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Asignación de licencias globales a usuarios/equipos.';

CREATE TABLE cuentas_fileserver (
  id_cuenta_fs                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario                  INT UNSIGNED NOT NULL,
  usuario_fileserver          VARCHAR(100) NOT NULL,
  id_estado_cuenta_fileserver INT UNSIGNED NOT NULL,
  created_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at                  DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (id_cuenta_fs),
  UNIQUE KEY uq_fs_usuario_fs (usuario_fileserver),
  KEY idx_fs_usuario (id_usuario),
  KEY idx_fs_estado (id_estado_cuenta_fileserver)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Cuentas de FileServer.';

-- =====================================================================
-- 5. WIFI / VPN
-- =====================================================================

CREATE TABLE grupo_wifi_vpn (
  id_grupo_wifi_vpn          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_grupo_wifi_vpn      VARCHAR(50)  NOT NULL,
  descripcion_grupo_wifi_vpn TEXT         NULL,
  created_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                 DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_grupo_wifi_vpn),
  UNIQUE KEY uq_grupo_wv_nombre (nombre_grupo_wifi_vpn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo: grupos WiFi/VPN.';

CREATE TABLE usuarios_wifi_vpn (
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
  KEY idx_user_wv_grupo (id_grupo_wifi_vpn),
  KEY idx_user_wv_estado (id_estado_acceso_red),
  CONSTRAINT chk_user_wv_tipo CHECK (tipo_usuario_wifi_vpn IN ('WIFI','VPN'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Usuarios/cuentas WiFi y VPN.';

CREATE TABLE acceso_red (
  id_acceso_red             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario_wifi_vpn       INT UNSIGNED NOT NULL,
  id_equipo                 INT UNSIGNED NULL,
  id_mac_equipo             INT UNSIGNED NULL,
  fecha_registro_acceso_red DATETIME     NULL,
  id_estado_acceso_red      INT UNSIGNED NOT NULL,
  created_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_acceso_red),
  KEY idx_acceso_red_user_wv (id_usuario_wifi_vpn),
  KEY idx_acceso_red_equipo (id_equipo),
  KEY idx_acceso_red_mac (id_mac_equipo),
  KEY idx_acceso_red_estado (id_estado_acceso_red)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Accesos WiFi/VPN registrados.';

-- =====================================================================
-- 6. RED FÍSICA Y LÓGICA
-- =====================================================================

CREATE TABLE racks (
  id_rack              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_ubicacion         INT UNSIGNED NULL,
  numero_rack          VARCHAR(50)  NOT NULL,
  piso_rack_ubicacion  VARCHAR(50)  NULL,
  numero_puertos_rack  INT UNSIGNED NULL,
  created_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_rack),
  UNIQUE KEY uq_racks_ubic_num (id_ubicacion, numero_rack),
  KEY idx_racks_ubicacion (id_ubicacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Racks físicos.';

CREATE TABLE switches (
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
  KEY idx_switches_rack (id_rack),
  CONSTRAINT chk_switch_poe CHECK (fpoe_switch IN (0,1)),
  CONSTRAINT chk_switch_ip  CHECK (ip_switch IS NULL OR ip_switch REGEXP '^([0-9]{1,3}\\.){3}[0-9]{1,3}$' OR ip_switch REGEXP '^[0-9a-fA-F:]+$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Inventario de switches físicos (IPv4/IPv6).';

CREATE TABLE patch_panels (
  id_patch_panel          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_rack                 INT UNSIGNED NOT NULL,
  numero_patch_panel      VARCHAR(50)  NOT NULL,
  numero_puertos_patch_panel INT UNSIGNED NULL,
  created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_patch_panel),
  UNIQUE KEY uq_pp_rack_num (id_rack, numero_patch_panel)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Patch panels dentro de racks.';

CREATE TABLE puertos_patch_panel (
  id_puerto_patch_panel     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_patch_panel            INT UNSIGNED NOT NULL,
  numero_puerto_patch_panel VARCHAR(50)  NOT NULL,
  created_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_puerto_patch_panel),
  UNIQUE KEY uq_ppp_pp_num (id_patch_panel, numero_puerto_patch_panel)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Puertos de patch panel.';

CREATE TABLE tipo_vlans (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo de VLANs (1..4094).';

CREATE TABLE puertos_switch (
  id_puerto             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_switch             INT UNSIGNED NOT NULL,
  numero_puerto_switch  VARCHAR(50)  NOT NULL,
  created_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_puerto),
  UNIQUE KEY uq_psw_switch_num (id_switch, numero_puerto_switch)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Puertos de switches.';

CREATE TABLE conexiones (
  id_conexion        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo          INT UNSIGNED NOT NULL,
  id_puerto          INT UNSIGNED NULL,
  id_mac_equipo      INT UNSIGNED NULL,
  id_vlan            INT UNSIGNED NULL,
  fecha_conexion     DATETIME     NULL,
  id_estado_conexion INT UNSIGNED NOT NULL,
  created_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_conexion),
  KEY idx_cnx_equipo (id_equipo),
  KEY idx_cnx_puerto (id_puerto),
  KEY idx_cnx_mac (id_mac_equipo),
  KEY idx_cnx_vlan (id_vlan),
  KEY idx_cnx_estado (id_estado_conexion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Conexiones físicas/lógicas equipo-red.';

-- =====================================================================
-- 6.5. RBAC: Roles, Permisos, Credenciales y Sesiones de la APLICACIÓN
-- =====================================================================
-- Control de acceso a nivel de aplicación (NO a nivel de servidor MariaDB).
-- Modelo clásico: usuarios ↔ roles ↔ permisos atómicos por módulo.
-- =====================================================================

CREATE TABLE modulos_aplicacion (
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
  COMMENT='Módulos de la aplicación (USUARIOS, EQUIPOS, REPORTES...).';

CREATE TABLE permisos_aplicacion (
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

CREATE TABLE roles_aplicacion (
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
  COMMENT='Roles de la aplicación (ADMIN, SOPORTE_TI, CONSULTA...).';

CREATE TABLE rol_permisos (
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
  COMMENT='Pivote N:M roles ↔ permisos.';

CREATE TABLE usuario_roles (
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
  COMMENT='Roles asignados a usuarios con vigencia opcional.';

CREATE TABLE credenciales_aplicacion (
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
    password_hash REGEXP '^\\$(2[ayb]|argon2(i|d|id)?|scrypt)\\$'
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Credenciales aplicativas. NUNCA texto plano (CHECK lo impide).';

CREATE TABLE intentos_login (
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
  COMMENT='Auditoría de intentos de login (incluye fallidos).';

CREATE TABLE sesiones_aplicacion (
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

-- =====================================================================
-- 7. AUDITORÍA (añadido por la auditoría de seguridad — V300)
-- =====================================================================

CREATE TABLE audit_log (
  id_audit       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ts             DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  db_user        VARCHAR(100)    NOT NULL,
  client_host    VARCHAR(255)    NULL,
  table_name     VARCHAR(64)     NOT NULL,
  action         ENUM('INSERT','UPDATE','DELETE') NOT NULL,
  row_pk         VARCHAR(64)     NULL,
  old_data       JSON            NULL,
  new_data       JSON            NULL,
  PRIMARY KEY (id_audit),
  KEY idx_audit_ts (ts),
  KEY idx_audit_table_action (table_name, action),
  KEY idx_audit_user (db_user)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Log de auditoría de cambios en tablas sensibles.';

-- =====================================================================
-- FOREIGN KEYS (todas separadas en V200 — aquí en bloque para schema.sql)
-- Política: ON UPDATE CASCADE, ON DELETE RESTRICT salvo donde se indique.
-- =====================================================================

ALTER TABLE unidades
  ADD CONSTRAINT fk_unidades_secretaria
  FOREIGN KEY (id_secretaria) REFERENCES secretarias(id_secretaria)
  ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE ubicaciones
  ADD CONSTRAINT fk_ubicaciones_unidad
  FOREIGN KEY (id_unidad) REFERENCES unidades(id_unidad)
  ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE usuarios
  ADD CONSTRAINT fk_usuarios_unidad FOREIGN KEY (id_unidad) REFERENCES unidades(id_unidad) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_usuarios_tipo_vinculacion FOREIGN KEY (id_tipo_vinculacion) REFERENCES tipo_vinculacion(id_tipo_vinculacion) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_usuarios_estado FOREIGN KEY (id_estado_usuario) REFERENCES estado_usuario(id_estado_usuario) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE contratos_usuario
  ADD CONSTRAINT fk_contratos_contratista FOREIGN KEY (id_usuario_contratista) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_contratos_supervisor  FOREIGN KEY (id_usuario_supervisor)  REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE alertas_contrato
  ADD CONSTRAINT fk_alertas_contrato FOREIGN KEY (id_contrato_usuario) REFERENCES contratos_usuario(id_contrato_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_alertas_supervisor FOREIGN KEY (id_usuario_supervisor) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_alertas_estado FOREIGN KEY (id_estado_alerta) REFERENCES estado_alerta(id_estado_alerta) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE usuarios_salida_temporal
  ADD CONSTRAINT fk_salida_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE usuarios_eliminados
  ADD CONSTRAINT fk_eliminados_salida FOREIGN KEY (id_salida_temporal) REFERENCES usuarios_salida_temporal(id_salida_temporal) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE usuarios_eliminados_contratos
  ADD CONSTRAINT fk_elim_contrato_user FOREIGN KEY (id_usuario_eliminado) REFERENCES usuarios_eliminados(id_usuario_eliminado) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE versiones_sistema_operativo
  ADD CONSTRAINT fk_version_so_so FOREIGN KEY (id_so) REFERENCES sistemas_operativos(id_so) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_version_so_clasif FOREIGN KEY (id_clasificacion_version_so) REFERENCES clasificacion_version_so(id_clasificacion_version_so) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE equipos
  ADD CONSTRAINT fk_equipos_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_tipo_dispositivo FOREIGN KEY (id_tipo_dispositivo) REFERENCES tipo_dispositivo(id_tipo_dispositivo) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_equipos_tipo_propiedad FOREIGN KEY (id_tipo_propiedad) REFERENCES tipo_propiedad(id_tipo_propiedad) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_equipos_version_so FOREIGN KEY (id_version_so_actual) REFERENCES versiones_sistema_operativo(id_version_so) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_estado FOREIGN KEY (id_estado_equipo) REFERENCES estado_equipo(id_estado_equipo) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_ubicacion FOREIGN KEY (id_ubicacion) REFERENCES ubicaciones(id_ubicacion) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_estado_act_so FOREIGN KEY (id_estado_actualizacion_so) REFERENCES estado_actualizacion_so(id_estado_actualizacion_so) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE revisiones_so_equipo
  ADD CONSTRAINT fk_revso_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_revso_version FOREIGN KEY (id_version_so_detectada) REFERENCES versiones_sistema_operativo(id_version_so) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_revso_estado_act FOREIGN KEY (id_estado_actualizacion_so) REFERENCES estado_actualizacion_so(id_estado_actualizacion_so) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE datos_internos_equipo
  ADD CONSTRAINT fk_datos_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE mac_equipos
  ADD CONSTRAINT fk_mac_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE evaluaciones_equipo
  ADD CONSTRAINT fk_eval_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_eval_cpu FOREIGN KEY (id_resultado_cpu) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_ram FOREIGN KEY (id_resultado_ram) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_disco FOREIGN KEY (id_resultado_disco) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_temp FOREIGN KEY (id_resultado_temperatura) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_estado_equipo FOREIGN KEY (id_estado_equipo) REFERENCES estado_equipo(id_estado_equipo) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE soporte
  ADD CONSTRAINT fk_soporte_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_soporte_tecnico FOREIGN KEY (id_usuario_tecnico) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE antivirus_equipo
  ADD CONSTRAINT fk_av_eq_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_av_eq_av FOREIGN KEY (id_antivirus) REFERENCES antivirus(id_antivirus) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_av_eq_origen FOREIGN KEY (id_tipo_origen_antivirus) REFERENCES tipo_origen_antivirus(id_tipo_origen_antivirus) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_av_eq_estado_agente FOREIGN KEY (id_estado_agente) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_av_eq_estado_control FOREIGN KEY (id_estado_control) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_av_eq_estado_prot FOREIGN KEY (id_estado_proteccion) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE validacion_antivirus
  ADD CONSTRAINT fk_val_av_eq FOREIGN KEY (id_antivirus_equipo) REFERENCES antivirus_equipo(id_antivirus_equipo) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_val_av_version FOREIGN KEY (id_resultado_version) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_val_av_agentes FOREIGN KEY (id_resultado_agentes) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_val_av_control FOREIGN KEY (id_resultado_control) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_val_av_prot FOREIGN KEY (id_resultado_proteccion) REFERENCES resultado_revision(id_resultado_revision) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE correos
  ADD CONSTRAINT fk_correos_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_correos_estado FOREIGN KEY (id_estado_correo) REFERENCES estado_correo(id_estado_correo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE correo_licencias
  ADD CONSTRAINT fk_corlic_correo FOREIGN KEY (id_correo) REFERENCES correos(id_correo) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_corlic_tipo FOREIGN KEY (id_tipo_licencia_correo) REFERENCES tipo_licencia_correo(id_tipo_licencia_correo) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_corlic_estado FOREIGN KEY (id_estado_licencia_asignada) REFERENCES estado_licencia_asignada(id_estado_licencia_asignada) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE licencias_globales
  ADD CONSTRAINT fk_licglob_tipo FOREIGN KEY (id_tipo_licencia_global) REFERENCES tipo_licencia_global(id_tipo_licencia_global) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE usuario_licencias_global
  ADD CONSTRAINT fk_ulg_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_ulg_licencia FOREIGN KEY (id_licencia_global) REFERENCES licencias_globales(id_licencia_global) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_ulg_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_ulg_estado FOREIGN KEY (id_estado_licencia_asignada) REFERENCES estado_licencia_asignada(id_estado_licencia_asignada) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE cuentas_fileserver
  ADD CONSTRAINT fk_fs_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_fs_estado FOREIGN KEY (id_estado_cuenta_fileserver) REFERENCES estado_cuenta_fileserver(id_estado_cuenta_fileserver) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE usuarios_wifi_vpn
  ADD CONSTRAINT fk_uwv_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_uwv_grupo FOREIGN KEY (id_grupo_wifi_vpn) REFERENCES grupo_wifi_vpn(id_grupo_wifi_vpn) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_uwv_estado FOREIGN KEY (id_estado_acceso_red) REFERENCES estado_acceso_red(id_estado_acceso_red) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE acceso_red
  ADD CONSTRAINT fk_ar_uwv FOREIGN KEY (id_usuario_wifi_vpn) REFERENCES usuarios_wifi_vpn(id_usuario_wifi_vpn) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_ar_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_ar_mac FOREIGN KEY (id_mac_equipo) REFERENCES mac_equipos(id_mac_equipo) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_ar_estado FOREIGN KEY (id_estado_acceso_red) REFERENCES estado_acceso_red(id_estado_acceso_red) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE racks
  ADD CONSTRAINT fk_racks_ubicacion FOREIGN KEY (id_ubicacion) REFERENCES ubicaciones(id_ubicacion) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE switches
  ADD CONSTRAINT fk_switches_rack FOREIGN KEY (id_rack) REFERENCES racks(id_rack) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE patch_panels
  ADD CONSTRAINT fk_pp_rack FOREIGN KEY (id_rack) REFERENCES racks(id_rack) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE puertos_patch_panel
  ADD CONSTRAINT fk_ppp_pp FOREIGN KEY (id_patch_panel) REFERENCES patch_panels(id_patch_panel) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE puertos_switch
  ADD CONSTRAINT fk_psw_switch FOREIGN KEY (id_switch) REFERENCES switches(id_switch) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE conexiones
  ADD CONSTRAINT fk_cnx_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_cnx_puerto FOREIGN KEY (id_puerto) REFERENCES puertos_switch(id_puerto) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_cnx_mac FOREIGN KEY (id_mac_equipo) REFERENCES mac_equipos(id_mac_equipo) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_cnx_vlan FOREIGN KEY (id_vlan) REFERENCES tipo_vlans(id_vlan) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_cnx_estado FOREIGN KEY (id_estado_conexion) REFERENCES estado_conexion(id_estado_conexion) ON UPDATE CASCADE ON DELETE RESTRICT;

-- FKs del bloque RBAC
ALTER TABLE permisos_aplicacion
  ADD CONSTRAINT fk_permiso_modulo FOREIGN KEY (id_modulo) REFERENCES modulos_aplicacion(id_modulo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE rol_permisos
  ADD CONSTRAINT fk_rp_rol FOREIGN KEY (id_rol) REFERENCES roles_aplicacion(id_rol) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_rp_permiso FOREIGN KEY (id_permiso) REFERENCES permisos_aplicacion(id_permiso) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_rp_asignado_por FOREIGN KEY (asignado_por) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE usuario_roles
  ADD CONSTRAINT fk_ur_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_ur_rol FOREIGN KEY (id_rol) REFERENCES roles_aplicacion(id_rol) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_ur_asignado_por FOREIGN KEY (asignado_por) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE credenciales_aplicacion
  ADD CONSTRAINT fk_cred_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE intentos_login
  ADD CONSTRAINT fk_intento_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE sesiones_aplicacion
  ADD CONSTRAINT fk_sesion_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE;

SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================================
-- 8. VISTAS SEGURAS (read-only, sin exponer columnas sensibles)
-- =====================================================================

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

-- =====================================================================
-- 9. STORED PROCEDURE (seguro: PREPARE + parámetros tipados)
-- =====================================================================

DELIMITER //

CREATE OR REPLACE PROCEDURE sp_buscar_usuario_por_cedula(IN p_cedula VARCHAR(20))
  COMMENT 'Búsqueda segura por cédula. Usa parámetros tipados — inmune a SQLi.'
  SQL SECURITY INVOKER
BEGIN
  -- Validación defensiva en el SP (defense-in-depth)
  IF p_cedula IS NULL OR p_cedula NOT REGEXP '^[0-9A-Z\\-]{4,20}$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cédula con formato inválido';
  END IF;

  SELECT id_usuario, cedula_usuario, primer_nombre_usuario, primer_apellido_usuario
    FROM usuarios
   WHERE cedula_usuario = p_cedula  -- parametrizado, NUNCA concatenado
     AND deleted_at IS NULL
   LIMIT 1;
END //

DELIMITER ;

-- =====================================================================
-- 10. TRIGGERS DE AUDITORÍA (tablas sensibles)
-- =====================================================================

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

DELIMITER ;

-- Triggers de validación de negocio (sustituyen CHECKs multi-columna no soportados)
DELIMITER //

CREATE OR REPLACE TRIGGER trg_contratos_supervisor_ins BEFORE INSERT ON contratos_usuario FOR EACH ROW
BEGIN
  IF NEW.id_usuario_supervisor = NEW.id_usuario_contratista THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El supervisor no puede ser el mismo contratista';
  END IF;
END //

CREATE OR REPLACE TRIGGER trg_contratos_supervisor_upd BEFORE UPDATE ON contratos_usuario FOR EACH ROW
BEGIN
  IF NEW.id_usuario_supervisor = NEW.id_usuario_contratista THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El supervisor no puede ser el mismo contratista';
  END IF;
END //

DELIMITER ;

-- =====================================================================
-- 12. RBAC: Vista de permisos efectivos + Function + SP de login
-- =====================================================================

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

DELIMITER //

CREATE OR REPLACE FUNCTION fn_usuario_tiene_permiso(
  p_id_usuario INT UNSIGNED,
  p_codigo_permiso VARCHAR(100)
) RETURNS TINYINT(1)
  DETERMINISTIC
  READS SQL DATA
  SQL SECURITY INVOKER
  COMMENT 'Devuelve 1 si el usuario tiene el permiso, 0 si no.'
BEGIN
  DECLARE v_tiene TINYINT(1);
  IF p_codigo_permiso NOT REGEXP '^[a-z_]+\\.[a-z_]+$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Código de permiso inválido';
  END IF;
  SELECT COUNT(*) > 0 INTO v_tiene
    FROM v_permisos_efectivos_usuario
   WHERE id_usuario = p_id_usuario AND codigo_permiso = p_codigo_permiso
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
  COMMENT 'Valida login. La app debe pasar el hash ya calculado (NUNCA texto plano).'
  SQL SECURITY INVOKER
proc_login: BEGIN
  DECLARE v_id_usuario INT UNSIGNED;
  DECLARE v_hash_almacenado VARCHAR(255);
  DECLARE v_intentos TINYINT UNSIGNED;
  DECLARE v_bloqueado_hasta DATETIME;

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
   WHERE username_aplicacion = p_username AND deleted_at IS NULL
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

-- =====================================================================
-- 11. PERMISOS FINOS sobre audit_log (la tabla ya existe en este punto)
-- =====================================================================
-- LIMITACIÓN MARIA-DB: los privilegios DB-level (`inventario_ti.*`) son
-- acumulativos. No se puede REVOKE de una sola tabla cuando el GRANT está
-- a nivel de BD. Si se requiere bloquear SELECT de inventario_app sobre
-- audit_log, hay que rediseñar el bootstrap para otorgar tabla-por-tabla.
-- Para esta auditoría se aplica defensa-en-profundidad vía trigger que
-- impide DELETE / UPDATE sobre audit_log (solo INSERT vía triggers).
GRANT SELECT ON inventario_ti.audit_log TO 'inventario_audit'@'%';

DELIMITER //
CREATE OR REPLACE TRIGGER trg_audit_log_no_update BEFORE UPDATE ON audit_log FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'audit_log es inmutable: UPDATE no permitido';
END //
CREATE OR REPLACE TRIGGER trg_audit_log_no_delete BEFORE DELETE ON audit_log FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'audit_log es inmutable: DELETE no permitido';
END //
DELIMITER ;

FLUSH PRIVILEGES;
