-- =====================================================================
-- V200 — Foreign Keys (todas las relaciones)
-- =====================================================================
-- Política por defecto: ON UPDATE CASCADE, ON DELETE RESTRICT.
-- Excepciones documentadas inline.
-- Ejecutar SOLO después de V001..V007 + V100.
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;
SET FOREIGN_KEY_CHECKS = 0;

-- --- Organización ---
ALTER TABLE unidades
  ADD CONSTRAINT fk_unidades_secretaria FOREIGN KEY (id_secretaria)
  REFERENCES secretarias(id_secretaria) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE ubicaciones
  ADD CONSTRAINT fk_ubicaciones_unidad FOREIGN KEY (id_unidad)
  REFERENCES unidades(id_unidad) ON UPDATE CASCADE ON DELETE RESTRICT;

-- --- Usuarios ---
ALTER TABLE usuarios
  ADD CONSTRAINT fk_usuarios_unidad           FOREIGN KEY (id_unidad)            REFERENCES unidades(id_unidad)                       ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_usuarios_tipo_vinculacion FOREIGN KEY (id_tipo_vinculacion)  REFERENCES tipo_vinculacion(id_tipo_vinculacion)     ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_usuarios_estado           FOREIGN KEY (id_estado_usuario)    REFERENCES estado_usuario(id_estado_usuario)         ON UPDATE CASCADE ON DELETE RESTRICT;

-- --- Contratos / Alertas ---
ALTER TABLE contratos_usuario
  ADD CONSTRAINT fk_contratos_contratista FOREIGN KEY (id_usuario_contratista) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_contratos_supervisor  FOREIGN KEY (id_usuario_supervisor)  REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE alertas_contrato
  ADD CONSTRAINT fk_alertas_contrato   FOREIGN KEY (id_contrato_usuario)  REFERENCES contratos_usuario(id_contrato_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_alertas_supervisor FOREIGN KEY (id_usuario_supervisor) REFERENCES usuarios(id_usuario)                   ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_alertas_estado     FOREIGN KEY (id_estado_alerta)      REFERENCES estado_alerta(id_estado_alerta)        ON UPDATE CASCADE ON DELETE RESTRICT;

-- --- Salida temporal / eliminados ---
ALTER TABLE usuarios_salida_temporal
  ADD CONSTRAINT fk_salida_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE usuarios_eliminados
  ADD CONSTRAINT fk_eliminados_salida FOREIGN KEY (id_salida_temporal) REFERENCES usuarios_salida_temporal(id_salida_temporal) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE usuarios_eliminados_contratos
  ADD CONSTRAINT fk_elim_contrato_user FOREIGN KEY (id_usuario_eliminado) REFERENCES usuarios_eliminados(id_usuario_eliminado) ON UPDATE CASCADE ON DELETE CASCADE;

-- --- SO / Equipos ---
ALTER TABLE versiones_sistema_operativo
  ADD CONSTRAINT fk_version_so_so     FOREIGN KEY (id_so)                       REFERENCES sistemas_operativos(id_so)                                 ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_version_so_clasif FOREIGN KEY (id_clasificacion_version_so) REFERENCES clasificacion_version_so(id_clasificacion_version_so)     ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE equipos
  ADD CONSTRAINT fk_equipos_usuario          FOREIGN KEY (id_usuario)                 REFERENCES usuarios(id_usuario)                          ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_tipo_dispositivo FOREIGN KEY (id_tipo_dispositivo)        REFERENCES tipo_dispositivo(id_tipo_dispositivo)         ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_equipos_tipo_propiedad   FOREIGN KEY (id_tipo_propiedad)          REFERENCES tipo_propiedad(id_tipo_propiedad)             ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_equipos_version_so       FOREIGN KEY (id_version_so_actual)       REFERENCES versiones_sistema_operativo(id_version_so)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_estado           FOREIGN KEY (id_estado_equipo)           REFERENCES estado_equipo(id_estado_equipo)               ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_ubicacion        FOREIGN KEY (id_ubicacion)               REFERENCES ubicaciones(id_ubicacion)                     ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_equipos_estado_act_so    FOREIGN KEY (id_estado_actualizacion_so) REFERENCES estado_actualizacion_so(id_estado_actualizacion_so) ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE revisiones_so_equipo
  ADD CONSTRAINT fk_revso_equipo     FOREIGN KEY (id_equipo)                  REFERENCES equipos(id_equipo)                            ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_revso_version    FOREIGN KEY (id_version_so_detectada)    REFERENCES versiones_sistema_operativo(id_version_so)    ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_revso_estado_act FOREIGN KEY (id_estado_actualizacion_so) REFERENCES estado_actualizacion_so(id_estado_actualizacion_so) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE datos_internos_equipo
  ADD CONSTRAINT fk_datos_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE mac_equipos
  ADD CONSTRAINT fk_mac_equipo FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE evaluaciones_equipo
  ADD CONSTRAINT fk_eval_equipo        FOREIGN KEY (id_equipo)                REFERENCES equipos(id_equipo)                            ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_eval_cpu           FOREIGN KEY (id_resultado_cpu)          REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_ram           FOREIGN KEY (id_resultado_ram)          REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_disco         FOREIGN KEY (id_resultado_disco)        REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_temp          FOREIGN KEY (id_resultado_temperatura)  REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_eval_estado_equipo FOREIGN KEY (id_estado_equipo)          REFERENCES estado_equipo(id_estado_equipo)              ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE soporte
  ADD CONSTRAINT fk_soporte_equipo  FOREIGN KEY (id_equipo)          REFERENCES equipos(id_equipo)  ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_soporte_tecnico FOREIGN KEY (id_usuario_tecnico) REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT;

-- --- Antivirus ---
ALTER TABLE antivirus_equipo
  ADD CONSTRAINT fk_av_eq_equipo         FOREIGN KEY (id_equipo)                REFERENCES equipos(id_equipo)                          ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_av_eq_av             FOREIGN KEY (id_antivirus)             REFERENCES antivirus(id_antivirus)                     ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_av_eq_origen         FOREIGN KEY (id_tipo_origen_antivirus) REFERENCES tipo_origen_antivirus(id_tipo_origen_antivirus) ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_av_eq_estado_agente  FOREIGN KEY (id_estado_agente)         REFERENCES resultado_revision(id_resultado_revision)   ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_av_eq_estado_control FOREIGN KEY (id_estado_control)        REFERENCES resultado_revision(id_resultado_revision)   ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_av_eq_estado_prot    FOREIGN KEY (id_estado_proteccion)     REFERENCES resultado_revision(id_resultado_revision)   ON UPDATE CASCADE ON DELETE SET NULL;

ALTER TABLE validacion_antivirus
  ADD CONSTRAINT fk_val_av_eq      FOREIGN KEY (id_antivirus_equipo)     REFERENCES antivirus_equipo(id_antivirus_equipo)        ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_val_av_version FOREIGN KEY (id_resultado_version)    REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_val_av_agentes FOREIGN KEY (id_resultado_agentes)    REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_val_av_control FOREIGN KEY (id_resultado_control)    REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_val_av_prot    FOREIGN KEY (id_resultado_proteccion) REFERENCES resultado_revision(id_resultado_revision)    ON UPDATE CASCADE ON DELETE SET NULL;

-- --- Correos / Licencias / FS ---
ALTER TABLE correos
  ADD CONSTRAINT fk_correos_usuario FOREIGN KEY (id_usuario)        REFERENCES usuarios(id_usuario)              ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_correos_estado  FOREIGN KEY (id_estado_correo)  REFERENCES estado_correo(id_estado_correo)   ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE correo_licencias
  ADD CONSTRAINT fk_corlic_correo FOREIGN KEY (id_correo)                  REFERENCES correos(id_correo)                                  ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_corlic_tipo   FOREIGN KEY (id_tipo_licencia_correo)    REFERENCES tipo_licencia_correo(id_tipo_licencia_correo)       ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_corlic_estado FOREIGN KEY (id_estado_licencia_asignada) REFERENCES estado_licencia_asignada(id_estado_licencia_asignada) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE licencias_globales
  ADD CONSTRAINT fk_licglob_tipo FOREIGN KEY (id_tipo_licencia_global) REFERENCES tipo_licencia_global(id_tipo_licencia_global) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE usuario_licencias_global
  ADD CONSTRAINT fk_ulg_usuario  FOREIGN KEY (id_usuario)                  REFERENCES usuarios(id_usuario)                                  ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_ulg_licencia FOREIGN KEY (id_licencia_global)          REFERENCES licencias_globales(id_licencia_global)                ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_ulg_equipo   FOREIGN KEY (id_equipo)                   REFERENCES equipos(id_equipo)                                    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_ulg_estado   FOREIGN KEY (id_estado_licencia_asignada) REFERENCES estado_licencia_asignada(id_estado_licencia_asignada) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE cuentas_fileserver
  ADD CONSTRAINT fk_fs_usuario FOREIGN KEY (id_usuario)                  REFERENCES usuarios(id_usuario)                              ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_fs_estado  FOREIGN KEY (id_estado_cuenta_fileserver) REFERENCES estado_cuenta_fileserver(id_estado_cuenta_fileserver) ON UPDATE CASCADE ON DELETE RESTRICT;

-- --- WiFi/VPN ---
ALTER TABLE usuarios_wifi_vpn
  ADD CONSTRAINT fk_uwv_usuario FOREIGN KEY (id_usuario)          REFERENCES usuarios(id_usuario)                  ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_uwv_grupo   FOREIGN KEY (id_grupo_wifi_vpn)   REFERENCES grupo_wifi_vpn(id_grupo_wifi_vpn)     ON UPDATE CASCADE ON DELETE RESTRICT,
  ADD CONSTRAINT fk_uwv_estado  FOREIGN KEY (id_estado_acceso_red) REFERENCES estado_acceso_red(id_estado_acceso_red) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE acceso_red
  ADD CONSTRAINT fk_ar_uwv    FOREIGN KEY (id_usuario_wifi_vpn) REFERENCES usuarios_wifi_vpn(id_usuario_wifi_vpn) ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_ar_equipo FOREIGN KEY (id_equipo)            REFERENCES equipos(id_equipo)                    ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_ar_mac    FOREIGN KEY (id_mac_equipo)        REFERENCES mac_equipos(id_mac_equipo)            ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_ar_estado FOREIGN KEY (id_estado_acceso_red) REFERENCES estado_acceso_red(id_estado_acceso_red) ON UPDATE CASCADE ON DELETE RESTRICT;

-- --- Red física/lógica ---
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
  ADD CONSTRAINT fk_cnx_equipo FOREIGN KEY (id_equipo)          REFERENCES equipos(id_equipo)                  ON UPDATE CASCADE ON DELETE CASCADE,
  ADD CONSTRAINT fk_cnx_puerto FOREIGN KEY (id_puerto)          REFERENCES puertos_switch(id_puerto)           ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_cnx_mac    FOREIGN KEY (id_mac_equipo)      REFERENCES mac_equipos(id_mac_equipo)          ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_cnx_vlan   FOREIGN KEY (id_vlan)            REFERENCES tipo_vlans(id_vlan)                 ON UPDATE CASCADE ON DELETE SET NULL,
  ADD CONSTRAINT fk_cnx_estado FOREIGN KEY (id_estado_conexion) REFERENCES estado_conexion(id_estado_conexion) ON UPDATE CASCADE ON DELETE RESTRICT;

SET FOREIGN_KEY_CHECKS = 1;
