-- =====================================================================
-- 07 · MANIPULACIÓN DE PARÁMETROS (Parameter Tampering)
-- =====================================================================
-- OBJETIVO: Verificar que las constraints del esquema protegen frente a
-- manipulación maliciosa de IDs, fechas y campos de negocio enviados
-- desde el cliente.
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) ID negativo o exageradamente grande
-- ---------------------------------------------------------------------
-- Todos los IDs son INT UNSIGNED: el motor rechaza negativos en STRICT_MODE.
-- ESPERADO: ERROR 1264 — Out of range value
-- INSERT INTO unidades (id_secretaria, nombre_unidad) VALUES (-1, 'X');

-- ---------------------------------------------------------------------
-- B) Fecha de fin de contrato anterior a fecha de inicio
-- ---------------------------------------------------------------------
-- Bloqueado por CHECK chk_contratos_fechas
-- ESPERADO: ERROR 4025 — CONSTRAINT chk_contratos_fechas failed
-- INSERT INTO contratos_usuario
--   (id_usuario_contratista, id_usuario_supervisor, fecha_inicio_contrato_usuario, fecha_fin_contrato_usuario)
-- VALUES (1, 2, '2025-12-31', '2025-01-01');

-- ---------------------------------------------------------------------
-- C) Supervisor = Contratista (escalada lógica)
-- ---------------------------------------------------------------------
-- Bloqueado por CHECK chk_contratos_supervisor_distinto
-- ESPERADO: ERROR 4025
-- INSERT INTO contratos_usuario
--   (id_usuario_contratista, id_usuario_supervisor, fecha_inicio_contrato_usuario, fecha_fin_contrato_usuario)
-- VALUES (1, 1, '2025-01-01', '2025-12-31');

-- ---------------------------------------------------------------------
-- D) MAC con formato arbitrario / SQL embebido
-- ---------------------------------------------------------------------
-- Bloqueado por CHECK chk_mac_wifi_formato
-- INSERT INTO mac_equipos (id_equipo, mac_wifi_equipo) VALUES (1, 'PAYLOAD\' OR 1=1--');
-- INSERT INTO mac_equipos (id_equipo, mac_wifi_equipo) VALUES (1, 'NO-ES-MAC');

-- ---------------------------------------------------------------------
-- E) VLAN fuera del rango permitido (1..4094)
-- ---------------------------------------------------------------------
-- Bloqueado por CHECK chk_vlan_rango
-- INSERT INTO tipo_vlans (numero_vlan, nombre_vlan) VALUES (9999, 'BAD');

-- ---------------------------------------------------------------------
-- F) Correo con formato inválido
-- ---------------------------------------------------------------------
-- Bloqueado por CHECK chk_correo_formato
-- INSERT INTO correos (id_usuario, correo_institucional_usuario, id_estado_correo)
-- VALUES (1, 'no-es-un-correo', 1);

-- ---------------------------------------------------------------------
-- G) Tipo de cuenta WiFi/VPN distinto a 'WIFI'/'VPN'
-- ---------------------------------------------------------------------
-- Bloqueado por CHECK chk_user_wv_tipo
-- INSERT INTO usuarios_wifi_vpn (id_usuario, id_grupo_wifi_vpn, usuario_wifi_vpn, tipo_usuario_wifi_vpn, id_estado_acceso_red)
-- VALUES (1, 1, 'jdoe', 'HACK', 1);

-- ---------------------------------------------------------------------
-- H) Listar todas las constraints CHECK activas (verificación)
-- ---------------------------------------------------------------------
SELECT CONSTRAINT_SCHEMA, TABLE_NAME, CONSTRAINT_NAME, LEVEL
  FROM information_schema.CHECK_CONSTRAINTS
 WHERE CONSTRAINT_SCHEMA = 'inventario_ti'
 ORDER BY TABLE_NAME, CONSTRAINT_NAME;

SELECT '07_parameter_tampering.sql' AS test_completado;
