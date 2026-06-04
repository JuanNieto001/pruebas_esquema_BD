-- Runner integral: ejecuta todos los CHECKs y captura el ERROR esperado.
USE inventario_ti;

SELECT '=== TEST A: SQLi cedula ===' AS test;
INSERT INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario) VALUES ('\' OR \'1\'=\'1', 'X','Y',1,1,1);

SELECT '=== TEST B: MAC malformed ===' AS test;
INSERT INTO mac_equipos (id_equipo, mac_wifi_equipo) VALUES (1, 'PAYLOAD\' OR 1=1--');

SELECT '=== TEST E: contratos fechas invertidas ===' AS test;
INSERT INTO contratos_usuario (id_usuario_contratista, id_usuario_supervisor, fecha_inicio_contrato_usuario, fecha_fin_contrato_usuario) VALUES (1, 2, '2025-12-31', '2025-01-01');

SELECT '=== TEST F: tipo wifi/vpn invalido ===' AS test;
INSERT INTO usuarios_wifi_vpn (id_usuario, id_grupo_wifi_vpn, usuario_wifi_vpn, tipo_usuario_wifi_vpn, id_estado_acceso_red) VALUES (1, 1, 'jdoe', 'HACK', 1);

SELECT '=== TEST G: SP rechaza payload SQLi ===' AS test;
CALL sp_buscar_usuario_por_cedula('\' OR \'1\'=\'1');

SELECT '=== TEST H: SP rechaza NULL ===' AS test;
CALL sp_buscar_usuario_por_cedula(NULL);

SELECT '=== TEST I: SP acepta cedula valida ===' AS test;
CALL sp_buscar_usuario_por_cedula('12345678');

SELECT '=== FIN ===' AS test;
