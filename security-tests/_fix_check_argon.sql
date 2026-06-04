USE inventario_ti;
ALTER TABLE credenciales_aplicacion
  DROP CONSTRAINT chk_cred_hash_no_plano,
  ADD CONSTRAINT chk_cred_hash_no_plano CHECK (
    password_hash REGEXP '^\\$(2[ayb]|argon2(i|d|id)?|scrypt)\\$'
  );

-- Verificación: ahora argon2id es aceptado
INSERT INTO secretarias (nombre_secretaria) VALUES ('TMP_ARGON');
INSERT INTO unidades (id_secretaria, nombre_unidad)
  SELECT id_secretaria, 'TMP_ARGON_U' FROM secretarias WHERE nombre_secretaria='TMP_ARGON';
INSERT INTO usuarios (cedula_usuario, primer_nombre_usuario, primer_apellido_usuario, id_unidad, id_tipo_vinculacion, id_estado_usuario)
  SELECT '77777777','ARGON','TEST', u.id_unidad, 1, 1
    FROM unidades u WHERE nombre_unidad='TMP_ARGON_U';

INSERT INTO credenciales_aplicacion (id_usuario, username_aplicacion, password_hash, password_algoritmo)
  SELECT id_usuario, 'argon_test', '$argon2id$v=19$m=65536,t=3,p=4$abc$xyz', 'argon2id'
    FROM usuarios WHERE cedula_usuario='77777777';

SELECT '✅ argon2id ACEPTADO' AS resultado;

-- Limpieza
DELETE FROM credenciales_aplicacion WHERE username_aplicacion='argon_test';
DELETE FROM usuarios WHERE cedula_usuario='77777777';
DELETE FROM unidades WHERE nombre_unidad='TMP_ARGON_U';
DELETE FROM secretarias WHERE nombre_secretaria='TMP_ARGON';
