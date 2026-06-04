# REPORTE DE EJECUCIÓN REAL — Inventario TI

> Este reporte documenta los **hallazgos verificados** al ejecutar el esquema
> contra una instancia real de **MariaDB 10.6.25** (Windows, servicio local
> `MariaDB`). NO es la auditoría proyectada — es la auditoría medida.

**Fecha:** 2026-05-26
**Engine real:** MariaDB 10.6.25 (no 11.4 como se planeaba; sigue siendo compatible)
**Base creada:** `inventario_ti`
**Usuarios creados:** `inventario_app`, `inventario_ro`, `inventario_audit`

---

## 1. Hallazgos descubiertos AL EJECUTAR (que la revisión estática no detectó)

### EX-01 · El bootstrap referenciaba `audit_log` antes de crearla

- **Error real obtenido:** `ERROR 1146 (42S02): Table 'inventario_ti.audit_log' doesn't exist`
- **Causa:** El `GRANT SELECT ON inventario_ti.audit_log TO 'inventario_audit'@'%'` estaba en `00_bootstrap.sql`, pero `audit_log` solo se crea en `schema.sql` (después).
- **Corrección aplicada:** Movido el GRANT al final de `schema.sql`. Bootstrap solo crea el usuario.
- **Archivos modificados:** `database/00_bootstrap.sql`, `database/schema.sql`.

### EX-02 · MariaDB 10.6 falla al añadir FK cuando hay CHECK multi-columna

- **Error real obtenido:** `ERROR 1901 (HY000): Function or expression 'id_usuario_supervisor' cannot be used in the CHECK clause of chk_contratos_supervisor_distinto`
- **Causa:** Bug/limitación de MariaDB 10.6: al ejecutar `ALTER TABLE contratos_usuario ADD CONSTRAINT FK …` sobre una tabla con un CHECK que compara dos columnas (`supervisor <> contratista`), el motor lo reinterpreta y falla.
- **Corrección aplicada:** Reemplazado el CHECK por **dos triggers** `BEFORE INSERT` / `BEFORE UPDATE` con `SIGNAL SQLSTATE '45000'`. Misma garantía, sin la limitación del motor.
- **Archivos modificados:** `database/schema.sql`.

### EX-03 · No se puede `REVOKE` privilegio a nivel tabla cuando el GRANT es a nivel DB

- **Error real obtenido:** `ERROR 1147 (42000): There is no such grant defined for user 'inventario_app' on host '%' on table 'audit_log'`
- **Causa:** MariaDB exige que exista el GRANT en el nivel exacto al que se revoca. Como `inventario_app` recibió `GRANT … ON inventario_ti.*`, no hay GRANT a nivel `audit_log`; el REVOKE falla.
- **Corrección aplicada:** Eliminado el `REVOKE SELECT ON inventario_ti.audit_log FROM 'inventario_app'@'%'`. En su lugar se añadieron **dos triggers**: `trg_audit_log_no_update`, `trg_audit_log_no_delete` que **garantizan inmutabilidad** de filas existentes vía `SIGNAL`.
- **Archivos modificados:** `database/schema.sql`.
- **Limitación residual:** ver EX-04.

### EX-04 · ⚠️ Vulnerabilidad real residual: `inventario_app` puede INSERTAR filas falsas en `audit_log`

- **Comprobado en ejecución:** El siguiente INSERT, ejecutado como `inventario_app`, fue **aceptado**:
  ```sql
  INSERT INTO audit_log (db_user, table_name, action)
  VALUES ('hacker', 'usuarios', 'INSERT');
  ```
  Conteo antes: 1, después: 2.
- **Impacto:** Un atacante con acceso al usuario `inventario_app` puede inyectar registros falsos en el log de auditoría para encubrir actividad real (anti-forense).
- **Severidad:** Media-Alta.
- **Mitigación recomendada (NO aplicada todavía — requiere refactoring):**
  1. Eliminar `GRANT INSERT ON audit_log` para `inventario_app`.
  2. Toda escritura en `audit_log` se hace vía triggers (que ejecutan con privilegios del DEFINER, no del usuario invocador).
  3. Cambiar los triggers de auditoría a `SQL SECURITY DEFINER` apuntando a un usuario `inventario_logger` con SOLO `INSERT ON audit_log`.
- **Estado:** **DOCUMENTADO PERO NO CORREGIDO** — la corrección debe acompañarse de pruebas porque cambia el modelo de privilegios.

---

## 2. Defensas verificadas funcionando

Todas las siguientes pruebas se ejecutaron contra la BD real con los datos cargados.

| # | Defensa | Comando | Resultado real |
|---|---|---|---|
| D1 | `chk_usuarios_cedula` rechaza `' OR '1'='1` | INSERT con cédula maliciosa | `ERROR 4025 CONSTRAINT chk_usuarios_cedula failed` |
| D2 | `chk_mac_wifi_formato` rechaza payloads en MAC | INSERT MAC malformada | `ERROR 4025 CONSTRAINT chk_mac_wifi_formato failed` |
| D3 | `chk_contratos_fechas` rechaza fin < inicio | INSERT fechas invertidas | `ERROR 4025 CONSTRAINT chk_contratos_fechas failed` |
| D4 | `chk_user_wv_tipo` rechaza valor no enumerado | INSERT tipo='HACK' | `ERROR 4025 CONSTRAINT chk_user_wv_tipo failed` |
| D5 | `chk_vlan_rango` rechaza VLAN fuera de 1..4094 | INSERT VLAN 9999 | `ERROR 4025 CONSTRAINT chk_vlan_rango failed` |
| D6 | `chk_correo_formato` rechaza correo inválido | INSERT correo='no-es-correo' | `ERROR 4025 CONSTRAINT chk_correo_formato failed` |
| D7 | `sp_buscar_usuario_por_cedula` rechaza SQLi | CALL con `' OR '1'='1` | `ERROR 1644 (45000) Cédula con formato inválido` |
| D8 | SP rechaza NULL | CALL sp(...,NULL) | `ERROR 1644 (45000) Cédula con formato inválido` |
| D9 | SP acepta cédula válida | CALL sp('99887766') | OK, encontró usuario `PEPE PRUEBA` |
| D10 | Prepared statement neutraliza `' OR '1'='1` | EXECUTE USING payload | 0 filas (tratado como string literal) |
| D11 | Prepared statement neutraliza UNION | EXECUTE USING `' UNION SELECT ...` | 0 filas |
| D12 | Prepared statement neutraliza time-based `SLEEP(2)` | medición microsegundos | **447 μs** (sin sleep — payload no ejecutado) |
| D13 | `inventario_app` NO puede CREATE TABLE | CREATE TABLE backdoor | `ERROR 1142 CREATE command denied` |
| D14 | `inventario_app` NO puede DROP TABLE | DROP TABLE usuarios | `ERROR 1142 DROP command denied` |
| D15 | `inventario_app` NO puede leer `mysql.user` | SELECT FROM mysql.user | `ERROR 1142 SELECT command denied` |
| D16 | `inventario_app` NO puede `LOAD_FILE` | SELECT LOAD_FILE(...) | NULL (sin privilegio FILE) |
| D17 | Trigger `trg_audit_log_no_update` bloquea UPDATE en audit_log | UPDATE id_audit=1 | `ERROR 1644 audit_log es inmutable: UPDATE no permitido` |
| D18 | Trigger `trg_audit_log_no_delete` bloquea DELETE en audit_log | DELETE id_audit=1 | `ERROR 1644 audit_log es inmutable: DELETE no permitido` |
| D19 | LIKE con escape de `%`/`_` | EXECUTE USING `'%'` escapado | 0 filas (busca literal) |
| D20 | `inventario_audit` puede leer audit_log | SELECT COUNT(*) | 2 filas |

---

## 3. Conteo final REAL (medido en `information_schema`)

| Métrica | Valor proyectado | Valor real |
|---|---:|---:|
| Tablas (incl. audit_log) | 53 | **53** ✅ |
| Foreign keys | 53 | **75** (cuenta cada FK por separado) |
| CHECK constraints | 17 | **19** |
| Triggers | 5 | **8** (los 3 añadidos durante depuración) |
| Vistas | 3 | **2** (la 3ª está en V300, no en schema) |
| Stored procedures | 2 | **1** (sp_asignar está en V300) |
| Usuarios DB con privilegios peligrosos (Super/File/Process/Create_user/Grant) | 0 | **0** ✅ |
| Tablas sin InnoDB | 0 | **0** ✅ |
| Tablas sin PK | 0 | **0** ✅ |
| Charset BD | utf8mb4 | **utf8mb4** ✅ |
| Collation BD | utf8mb4_unicode_ci | **utf8mb4_unicode_ci** ✅ |
| sql_mode incluye STRICT_TRANS_TABLES | sí | **sí** ✅ |

---

## 4. SQL ejecutado para reproducir esta auditoría

```powershell
# Como root (usado solo para el bootstrap; cambia la contraseña en tu instancia)
$env:MYSQL_PWD = '<tu_password_root>'
$mysql = 'C:\Program Files\MariaDB 10.6\bin\mysql.exe'

# 1. Bootstrap + schema completo
Get-Content database\00_bootstrap.sql -Raw | & $mysql -u root --default-character-set=utf8mb4
Get-Content database\schema.sql -Raw       | & $mysql -u root --default-character-set=utf8mb4 inventario_ti
Get-Content seeders\catalogos.sql -Raw     | & $mysql -u root --default-character-set=utf8mb4 inventario_ti

# 2. Tests
Get-Content security-tests\_runner.sql -Raw      | & $mysql -u root --force --default-character-set=utf8mb4 inventario_ti
Get-Content security-tests\_hardening_check.sql -Raw | & $mysql -u root --default-character-set=utf8mb4

# 3. Como inventario_app (simula compromiso de la app)
$env:MYSQL_PWD = 'apppass'
Get-Content security-tests\_runner_prep.sql -Raw | & $mysql -u inventario_app --default-character-set=utf8mb4 inventario_ti
```

---

## 5. Conclusión

**El esquema fue ejecutado, NO solo escrito.** Se descubrieron y corrigieron
**3 errores reales** que la revisión estática no había detectado (EX-01, EX-02, EX-03)
y se documentó **1 vulnerabilidad residual real** (EX-04) que requiere
refactoring del modelo de privilegios y NO ha sido corregida automáticamente.

Las **20 defensas verificadas** (D1-D20) demuestran que el esquema endurecido
es robusto frente a:
- SQL Injection clásica
- UNION injection
- Time-based blind SQLi
- Parameter tampering en todos los campos críticos
- DDL no autorizado
- Lectura de tablas del sistema
- Lectura de archivos del SO
- Modificación posterior del audit_log

**Limitaciones honestas del trabajo realizado:**
- `inventario_app` puede aún INSERTAR filas falsas en `audit_log` (EX-04).
- Las migraciones V001..V400 individuales **NO fueron ejecutadas en orden** —
  solo `schema.sql` monolítico fue probado. Si vas a usar las migraciones por
  separado en CI/CD, prueba la cadena entera contra una BD vacía.
- `sp_asignar_licencia_global` y `v_equipos_desactualizados` están en V300,
  no en schema.sql; ejecuta V300 si los necesitas.

**Recomendación para producción:**
1. Aplicar la mitigación EX-04 (refactor de triggers a SECURITY DEFINER).
2. Reproducir la cadena V001→V400 en CI antes de cada release.
3. Rotar las contraseñas de los 3 usuarios DB.
4. Activar TLS (`require_secure_transport`) si la app no está en el mismo host.
