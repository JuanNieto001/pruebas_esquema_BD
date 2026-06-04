-- =====================================================================
-- seeders/catalogos.sql — Datos semilla de catálogos
-- =====================================================================
-- Idempotente: usa INSERT IGNORE.
-- Cubre TODOS los catálogos del modelo. Igual a V400 + algunos sistemas
-- operativos de ejemplo para reportes inmediatos.
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

-- Catálogos de estado / control
INSERT IGNORE INTO estado_usuario           (nombre_estado_usuario)           VALUES ('Activo'),('Suspendido'),('Retirado temporal'),('Pendiente de depuración');
INSERT IGNORE INTO estado_correo            (nombre_estado_correo)            VALUES ('Activo'),('Inhabilitado'),('Suspendido'),('Bloqueado'),('Eliminado'),('Pendiente');
INSERT IGNORE INTO estado_alerta            (nombre_estado_alerta)            VALUES ('Pendiente'),('Enviada'),('Leída'),('Gestionada'),('Vencida'),('Cerrada');
INSERT IGNORE INTO estado_acceso_red        (nombre_estado_acceso_red)        VALUES ('Activo'),('Suspendido'),('Revocado'),('Retirado'),('Pendiente');
INSERT IGNORE INTO estado_cuenta_fileserver (nombre_estado_cuenta_fileserver) VALUES ('Activa'),('Suspendida'),('Retirada'),('Bloqueada'),('Pendiente');
INSERT IGNORE INTO estado_licencia_asignada (nombre_estado_licencia_asignada) VALUES ('Activa'),('Vencida'),('Suspendida'),('Retirada'),('Pendiente'),('Reasignada');
INSERT IGNORE INTO resultado_revision       (nombre_resultado_revision)       VALUES ('Cumple'),('No cumple'),('Pendiente'),('No aplica'),('Requiere revisión');
INSERT IGNORE INTO estado_actualizacion_so  (nombre_estado_actualizacion_so)  VALUES ('Actualizado'),('Desactualizado'),('Pendiente'),('No aplica');
INSERT IGNORE INTO clasificacion_version_so (nombre_clasificacion_version_so) VALUES ('Objetivo'),('Permitida'),('Desactualizada'),('Obsoleta'),('No permitida');
INSERT IGNORE INTO estado_conexion          (nombre_estado_conexion)          VALUES ('Activa'),('Inactiva'),('Suspendida'),('Retirada'),('Pendiente');

-- Tipos
INSERT IGNORE INTO tipo_vinculacion  (nombre_tipo_vinculacion) VALUES ('Planta'),('Contratista'),('Provisional'),('Pasante'),('Tercero');
INSERT IGNORE INTO tipo_dispositivo  (nombre_tipo_dispositivo) VALUES ('Portátil'),('Escritorio'),('Impresora'),('Servidor'),('AP'),('Switch'),('UPS'),('CCTV'),('Scanner');
INSERT IGNORE INTO tipo_propiedad    (nombre_tipo_propiedad)   VALUES ('Institucional'),('Personal'),('Arrendado'),('Comodato');
INSERT IGNORE INTO estado_equipo     (nombre_estado_equipo)    VALUES ('En uso'),('Disponible'),('Mantenimiento'),('Dañado'),('Baja'),('Pendiente');

INSERT IGNORE INTO tipo_origen_antivirus (nombre_tipo_origen_antivirus, descripcion_tipo_origen_antivirus) VALUES
  ('Gobernación', 'Antivirus institucional gestionado por TI'),
  ('Personal', 'Antivirus en equipo personal del usuario'),
  ('Proveedor externo', 'Antivirus suministrado por proveedor'),
  ('Otro', 'Otro origen no clasificado');

INSERT IGNORE INTO tipo_licencia_correo (nombre_tipo_licencia_correo) VALUES
  ('Solo correo'),('Microsoft 365'),('Teams'),('Exchange'),('Sin licencia');

INSERT IGNORE INTO tipo_licencia_global (nombre_tipo_licencia_global, fabricante_licencia_global, categoria_licencia_global) VALUES
  ('AutoCAD', 'Autodesk', 'Diseño'),
  ('Adobe Creative Cloud', 'Adobe', 'Diseño'),
  ('SPSS', 'IBM', 'Estadística'),
  ('Office Profesional', 'Microsoft', 'Ofimática');

-- Antivirus catálogo
INSERT IGNORE INTO antivirus (nombre_antivirus, fabricante_antivirus, descripcion_antivirus) VALUES
  ('Kaspersky', 'Kaspersky Lab', 'Antivirus institucional'),
  ('Windows Defender', 'Microsoft', 'Antivirus integrado en Windows 10/11'),
  ('ESET NOD32', 'ESET', 'Antivirus alternativo'),
  ('Bitdefender', 'Bitdefender', 'Antivirus de proveedor externo');

-- Sistemas operativos típicos (necesarios antes de cargar equipos)
INSERT IGNORE INTO sistemas_operativos (nombre_sistema_operativo, fabricante, edicion) VALUES
  ('Windows 10', 'Microsoft', 'Pro'),
  ('Windows 11', 'Microsoft', 'Pro'),
  ('Windows 11', 'Microsoft', 'Enterprise'),
  ('Ubuntu', 'Canonical', 'Desktop');

-- VLANs típicas
INSERT IGNORE INTO tipo_vlans (numero_vlan, nombre_vlan, tipo_vlan) VALUES
  (1, 'Default', 'default'),
  (10, 'Administración', 'current'),
  (20, 'Funcionarios', 'current'),
  (30, 'Visitantes', 'current'),
  (99, 'Nativa', 'nativa');

-- Grupos WiFi/VPN
INSERT IGNORE INTO grupo_wifi_vpn (nombre_grupo_wifi_vpn, descripcion_grupo_wifi_vpn) VALUES
  ('WIFI-INTERNO', 'Acceso WiFi para funcionarios y equipos institucionales'),
  ('WIFI-INVITADOS', 'Acceso WiFi para visitantes'),
  ('VPN-CONTRATISTAS', 'Acceso VPN para contratistas'),
  ('VPN-ADMIN', 'Acceso VPN para personal de TI');
