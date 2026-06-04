-- =====================================================================
-- seeders/rbac.sql — Datos semilla de RBAC (módulos, permisos, roles)
-- =====================================================================
-- Idempotente. Carga el sistema con 5 roles típicos y ~40 permisos atómicos.
-- =====================================================================
SET NAMES utf8mb4;
USE inventario_ti;

-- ---------------------------------------------------------------------
-- MÓDULOS
-- ---------------------------------------------------------------------
INSERT IGNORE INTO modulos_aplicacion (codigo_modulo, nombre_modulo, descripcion_modulo, orden_modulo) VALUES
  ('USUARIOS',  'Usuarios y contratos', 'Gestión de usuarios, contratos y alertas', 10),
  ('EQUIPOS',   'Inventario de equipos', 'Equipos, MAC, soporte y evaluaciones', 20),
  ('SIST_OP',        'Sistemas operativos', 'Catálogo de SO, versiones y revisiones', 25),
  ('ANTIVIRUS', 'Antivirus', 'Antivirus y validaciones', 30),
  ('CORREOS',   'Correos y licencias', 'Correos institucionales y licencias', 40),
  ('FILESERVER','FileServer', 'Cuentas de FileServer', 45),
  ('WIFI_VPN',  'WiFi y VPN', 'Usuarios WiFi/VPN y accesos a red', 50),
  ('RED',       'Red física y lógica', 'Racks, switches, patch panels, VLAN', 60),
  ('REPORTES',  'Reportes', 'Generación y exportación de reportes', 70),
  ('AUDITORIA', 'Auditoría', 'Log de auditoría y eventos del sistema', 80),
  ('SEGURIDAD', 'Roles y permisos', 'Gestión de RBAC de la aplicación', 90);

-- ---------------------------------------------------------------------
-- PERMISOS — formato modulo.accion (snake_case)
-- ---------------------------------------------------------------------
INSERT IGNORE INTO permisos_aplicacion (id_modulo, codigo_permiso, nombre_permiso, tipo_accion, es_permiso_sistema) VALUES
  -- USUARIOS
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'usuarios.ver',       'Ver usuarios',       'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'usuarios.crear',     'Crear usuarios',     'crear', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'usuarios.editar',    'Editar usuarios',    'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'usuarios.eliminar',  'Eliminar usuarios',  'eliminar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'contratos.ver',      'Ver contratos',      'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'contratos.crear',    'Crear contratos',    'crear', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'contratos.editar',   'Editar contratos',   'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='USUARIOS'),  'contratos.aprobar',  'Aprobar contratos',  'aprobar', 1),

  -- EQUIPOS
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='EQUIPOS'),   'equipos.ver',        'Ver equipos',        'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='EQUIPOS'),   'equipos.crear',      'Crear equipos',      'crear', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='EQUIPOS'),   'equipos.editar',     'Editar equipos',     'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='EQUIPOS'),   'equipos.eliminar',   'Eliminar equipos',   'eliminar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='EQUIPOS'),   'equipos.asignar',    'Asignar equipos',    'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='EQUIPOS'),   'soporte.ver',        'Ver soportes',       'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='EQUIPOS'),   'soporte.crear',      'Registrar soporte',  'crear', 1),

  -- SO
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SIST_OP'),        'so.ver',             'Ver SO',             'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SIST_OP'),        'so.editar',          'Editar SO',          'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SIST_OP'),        'revisiones.ver',     'Ver revisiones',     'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SIST_OP'),        'revisiones.crear',   'Crear revisión',     'crear', 1),

  -- ANTIVIRUS
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='ANTIVIRUS'), 'antivirus.ver',      'Ver antivirus',      'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='ANTIVIRUS'), 'antivirus.editar',   'Editar antivirus',   'editar', 1),

  -- CORREOS
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='CORREOS'),   'correos.ver',        'Ver correos',        'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='CORREOS'),   'correos.crear',      'Crear correos',      'crear', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='CORREOS'),   'correos.editar',     'Editar correos',     'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='CORREOS'),   'licencias.ver',      'Ver licencias',      'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='CORREOS'),   'licencias.asignar',  'Asignar licencias',  'editar', 1),

  -- FILESERVER
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='FILESERVER'),'fileserver.ver',     'Ver FileServer',     'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='FILESERVER'),'fileserver.crear',   'Crear cuenta FS',    'crear', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='FILESERVER'),'fileserver.editar',  'Editar cuenta FS',   'editar', 1),

  -- WIFI_VPN
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='WIFI_VPN'),  'wifi_vpn.ver',       'Ver WiFi/VPN',       'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='WIFI_VPN'),  'wifi_vpn.crear',     'Crear acceso',       'crear', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='WIFI_VPN'),  'wifi_vpn.revocar',   'Revocar acceso',     'editar', 1),

  -- RED
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='RED'),       'red.ver',            'Ver red',            'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='RED'),       'red.editar',         'Editar red',         'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='RED'),       'red.administrar',    'Administrar red',    'admin', 1),

  -- REPORTES
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='REPORTES'),  'reportes.ver',       'Ver reportes',       'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='REPORTES'),  'reportes.exportar',  'Exportar reportes',  'exportar', 1),

  -- AUDITORIA
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='AUDITORIA'), 'auditoria.ver',      'Ver auditoría',      'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='AUDITORIA'), 'auditoria.exportar', 'Exportar auditoría', 'exportar', 1),

  -- SEGURIDAD (gestión RBAC)
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SEGURIDAD'), 'seguridad.ver',      'Ver roles',          'ver', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SEGURIDAD'), 'seguridad.editar',   'Editar roles',       'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SEGURIDAD'), 'seguridad.asignar',  'Asignar roles',      'editar', 1),
  ((SELECT id_modulo FROM modulos_aplicacion WHERE codigo_modulo='SEGURIDAD'), 'seguridad.admin',    'Administración total','admin', 1);

-- ---------------------------------------------------------------------
-- ROLES PREDEFINIDOS
-- ---------------------------------------------------------------------
INSERT IGNORE INTO roles_aplicacion (codigo_rol, nombre_rol, descripcion_rol, es_rol_sistema) VALUES
  ('ADMIN',       'Administrador',     'Acceso total a todos los módulos y administración de roles', 1),
  ('SOPORTE_TI',  'Soporte TI',        'Gestión operativa: equipos, soporte, correos, WiFi/VPN, FileServer', 1),
  ('SUPERVISOR',  'Supervisor',        'Visualiza información del área y aprueba contratos', 1),
  ('CONSULTA',    'Consulta',          'Solo lectura — sin permisos de modificación', 1),
  ('AUDITOR',     'Auditor',           'Lectura completa + acceso al log de auditoría', 1);

-- ---------------------------------------------------------------------
-- ASIGNACIÓN DE PERMISOS A ROLES
-- ---------------------------------------------------------------------

-- ADMIN: todos los permisos
INSERT IGNORE INTO rol_permisos (id_rol, id_permiso)
SELECT r.id_rol, p.id_permiso
  FROM roles_aplicacion r CROSS JOIN permisos_aplicacion p
 WHERE r.codigo_rol = 'ADMIN';

-- SOPORTE_TI: operación diaria (sin seguridad ni eliminación de usuarios)
INSERT IGNORE INTO rol_permisos (id_rol, id_permiso)
SELECT r.id_rol, p.id_permiso
  FROM roles_aplicacion r CROSS JOIN permisos_aplicacion p
 WHERE r.codigo_rol = 'SOPORTE_TI'
   AND p.codigo_permiso IN (
     'usuarios.ver','usuarios.crear','usuarios.editar',
     'contratos.ver',
     'equipos.ver','equipos.crear','equipos.editar','equipos.asignar',
     'soporte.ver','soporte.crear',
     'so.ver','so.editar','revisiones.ver','revisiones.crear',
     'antivirus.ver','antivirus.editar',
     'correos.ver','correos.crear','correos.editar',
     'licencias.ver','licencias.asignar',
     'fileserver.ver','fileserver.crear','fileserver.editar',
     'wifi_vpn.ver','wifi_vpn.crear','wifi_vpn.revocar',
     'red.ver','red.editar',
     'reportes.ver','reportes.exportar'
   );

-- SUPERVISOR: ver todo de su área + aprobar contratos
INSERT IGNORE INTO rol_permisos (id_rol, id_permiso)
SELECT r.id_rol, p.id_permiso
  FROM roles_aplicacion r CROSS JOIN permisos_aplicacion p
 WHERE r.codigo_rol = 'SUPERVISOR'
   AND p.codigo_permiso IN (
     'usuarios.ver',
     'contratos.ver','contratos.aprobar',
     'equipos.ver',
     'correos.ver','licencias.ver',
     'fileserver.ver','wifi_vpn.ver',
     'reportes.ver','reportes.exportar'
   );

-- CONSULTA: solo lecturas básicas
INSERT IGNORE INTO rol_permisos (id_rol, id_permiso)
SELECT r.id_rol, p.id_permiso
  FROM roles_aplicacion r CROSS JOIN permisos_aplicacion p
 WHERE r.codigo_rol = 'CONSULTA'
   AND p.tipo_accion = 'ver'
   AND p.codigo_permiso NOT IN ('auditoria.ver','seguridad.ver');

-- AUDITOR: todas las lecturas + auditoría
INSERT IGNORE INTO rol_permisos (id_rol, id_permiso)
SELECT r.id_rol, p.id_permiso
  FROM roles_aplicacion r CROSS JOIN permisos_aplicacion p
 WHERE r.codigo_rol = 'AUDITOR'
   AND (p.tipo_accion IN ('ver','exportar')
        OR p.codigo_permiso = 'auditoria.ver');
