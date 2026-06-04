-- =====================================================================
-- V100 — Índices secundarios para rendimiento
-- =====================================================================
-- Política: NO duplicar índices que MariaDB crea automáticamente para
-- UNIQUE/PRIMARY. Se añaden los índices que mejoran joins y filtros frecuentes.
-- Usar  CREATE INDEX ... ALGORITHM=INPLACE  cuando el motor lo permita.
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

-- --- Organización / Usuarios ---
CREATE INDEX IF NOT EXISTS idx_unidades_secretaria      ON unidades(id_secretaria);
CREATE INDEX IF NOT EXISTS idx_ubicaciones_unidad       ON ubicaciones(id_unidad);
CREATE INDEX IF NOT EXISTS idx_usuarios_unidad          ON usuarios(id_unidad);
CREATE INDEX IF NOT EXISTS idx_usuarios_tipo_vinc       ON usuarios(id_tipo_vinculacion);
CREATE INDEX IF NOT EXISTS idx_usuarios_estado          ON usuarios(id_estado_usuario);
CREATE INDEX IF NOT EXISTS idx_usuarios_apellidos       ON usuarios(primer_apellido_usuario, segundo_apellido_usuario);
CREATE INDEX IF NOT EXISTS idx_usuarios_deleted_at      ON usuarios(deleted_at);

CREATE INDEX IF NOT EXISTS idx_contratos_supervisor     ON contratos_usuario(id_usuario_supervisor);
CREATE INDEX IF NOT EXISTS idx_contratos_fechas         ON contratos_usuario(fecha_inicio_contrato_usuario, fecha_fin_contrato_usuario);

CREATE INDEX IF NOT EXISTS idx_alertas_contrato         ON alertas_contrato(id_contrato_usuario);
CREATE INDEX IF NOT EXISTS idx_alertas_supervisor       ON alertas_contrato(id_usuario_supervisor);
CREATE INDEX IF NOT EXISTS idx_alertas_estado           ON alertas_contrato(id_estado_alerta);
CREATE INDEX IF NOT EXISTS idx_alertas_fecha_gen        ON alertas_contrato(fecha_generacion_alerta);

CREATE INDEX IF NOT EXISTS idx_salida_temp_cedula       ON usuarios_salida_temporal(cedula_usuario_salida_temporal);
CREATE INDEX IF NOT EXISTS idx_salida_temp_fecha_elim   ON usuarios_salida_temporal(fecha_eliminacion_programada_salida_temporal);

CREATE INDEX IF NOT EXISTS idx_eliminados_salida_temp   ON usuarios_eliminados(id_salida_temporal);
CREATE INDEX IF NOT EXISTS idx_eliminados_cedula        ON usuarios_eliminados(cedula_usuario_eliminado);
CREATE INDEX IF NOT EXISTS idx_eliminados_fecha_elim    ON usuarios_eliminados(fecha_eliminado_usuario_eliminado);
CREATE INDEX IF NOT EXISTS idx_eliminados_reactiv       ON usuarios_eliminados(fecha_reactivacion_maxima_usuario_eliminado);

CREATE INDEX IF NOT EXISTS idx_elim_contrato_usuario    ON usuarios_eliminados_contratos(id_usuario_eliminado);
CREATE INDEX IF NOT EXISTS idx_elim_contrato_fechas     ON usuarios_eliminados_contratos(fecha_inicio_contrato_usuario_eliminado, fecha_fin_contrato_usuario_eliminado);

-- --- Equipos ---
CREATE INDEX IF NOT EXISTS idx_versionso_clasif         ON versiones_sistema_operativo(id_clasificacion_version_so);
CREATE INDEX IF NOT EXISTS idx_equipos_usuario          ON equipos(id_usuario);
CREATE INDEX IF NOT EXISTS idx_equipos_tipo_disp        ON equipos(id_tipo_dispositivo);
CREATE INDEX IF NOT EXISTS idx_equipos_tipo_prop        ON equipos(id_tipo_propiedad);
CREATE INDEX IF NOT EXISTS idx_equipos_version_so       ON equipos(id_version_so_actual);
CREATE INDEX IF NOT EXISTS idx_equipos_estado           ON equipos(id_estado_equipo);
CREATE INDEX IF NOT EXISTS idx_equipos_ubicacion        ON equipos(id_ubicacion);
CREATE INDEX IF NOT EXISTS idx_equipos_estado_act_so    ON equipos(id_estado_actualizacion_so);
CREATE INDEX IF NOT EXISTS idx_equipos_nombre_asig      ON equipos(nombre_asignado);
CREATE INDEX IF NOT EXISTS idx_equipos_deleted_at       ON equipos(deleted_at);

CREATE INDEX IF NOT EXISTS idx_revso_equipo_fecha       ON revisiones_so_equipo(id_equipo, fecha_revision_so);
CREATE INDEX IF NOT EXISTS idx_revso_version            ON revisiones_so_equipo(id_version_so_detectada);
CREATE INDEX IF NOT EXISTS idx_revso_estado_act         ON revisiones_so_equipo(id_estado_actualizacion_so);

CREATE INDEX IF NOT EXISTS idx_eval_equipo_fecha        ON evaluaciones_equipo(id_equipo, fecha_evaluacion);
CREATE INDEX IF NOT EXISTS idx_eval_estado_equipo       ON evaluaciones_equipo(id_estado_equipo);

CREATE INDEX IF NOT EXISTS idx_soporte_equipo           ON soporte(id_equipo);
CREATE INDEX IF NOT EXISTS idx_soporte_tecnico          ON soporte(id_usuario_tecnico);
CREATE INDEX IF NOT EXISTS idx_soporte_fecha            ON soporte(fecha_soporte);

-- --- Antivirus ---
CREATE INDEX IF NOT EXISTS idx_av_eq_av                 ON antivirus_equipo(id_antivirus);
CREATE INDEX IF NOT EXISTS idx_av_eq_origen             ON antivirus_equipo(id_tipo_origen_antivirus);
CREATE INDEX IF NOT EXISTS idx_val_av_equipo            ON validacion_antivirus(id_antivirus_equipo);
CREATE INDEX IF NOT EXISTS idx_val_av_fecha             ON validacion_antivirus(fecha_validacion_antivirus);

-- --- Correos / Licencias / FS ---
CREATE INDEX IF NOT EXISTS idx_correos_estado           ON correos(id_estado_correo);
CREATE INDEX IF NOT EXISTS idx_correos_deleted_at       ON correos(deleted_at);
CREATE INDEX IF NOT EXISTS idx_correolic_tipo           ON correo_licencias(id_tipo_licencia_correo);
CREATE INDEX IF NOT EXISTS idx_correolic_estado         ON correo_licencias(id_estado_licencia_asignada);
CREATE INDEX IF NOT EXISTS idx_licglob_tipo             ON licencias_globales(id_tipo_licencia_global);
CREATE INDEX IF NOT EXISTS idx_ulg_licencia             ON usuario_licencias_global(id_licencia_global);
CREATE INDEX IF NOT EXISTS idx_ulg_equipo               ON usuario_licencias_global(id_equipo);
CREATE INDEX IF NOT EXISTS idx_ulg_estado               ON usuario_licencias_global(id_estado_licencia_asignada);
CREATE INDEX IF NOT EXISTS idx_fs_usuario               ON cuentas_fileserver(id_usuario);
CREATE INDEX IF NOT EXISTS idx_fs_estado                ON cuentas_fileserver(id_estado_cuenta_fileserver);
CREATE INDEX IF NOT EXISTS idx_fs_deleted_at            ON cuentas_fileserver(deleted_at);

-- --- WiFi/VPN ---
CREATE INDEX IF NOT EXISTS idx_uwv_grupo                ON usuarios_wifi_vpn(id_grupo_wifi_vpn);
CREATE INDEX IF NOT EXISTS idx_uwv_estado               ON usuarios_wifi_vpn(id_estado_acceso_red);
CREATE INDEX IF NOT EXISTS idx_uwv_deleted_at           ON usuarios_wifi_vpn(deleted_at);
CREATE INDEX IF NOT EXISTS idx_ar_uwv                   ON acceso_red(id_usuario_wifi_vpn);
CREATE INDEX IF NOT EXISTS idx_ar_equipo                ON acceso_red(id_equipo);
CREATE INDEX IF NOT EXISTS idx_ar_mac                   ON acceso_red(id_mac_equipo);
CREATE INDEX IF NOT EXISTS idx_ar_estado                ON acceso_red(id_estado_acceso_red);

-- --- Red física/lógica ---
CREATE INDEX IF NOT EXISTS idx_racks_ubicacion          ON racks(id_ubicacion);
CREATE INDEX IF NOT EXISTS idx_switches_rack            ON switches(id_rack);
CREATE INDEX IF NOT EXISTS idx_cnx_equipo               ON conexiones(id_equipo);
CREATE INDEX IF NOT EXISTS idx_cnx_puerto               ON conexiones(id_puerto);
CREATE INDEX IF NOT EXISTS idx_cnx_mac                  ON conexiones(id_mac_equipo);
CREATE INDEX IF NOT EXISTS idx_cnx_vlan                 ON conexiones(id_vlan);
CREATE INDEX IF NOT EXISTS idx_cnx_estado               ON conexiones(id_estado_conexion);
