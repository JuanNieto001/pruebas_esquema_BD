# Inventario TI - Gobernación · MariaDB

Auditoría profesional de base de datos para el sistema de **Inventario TI**.
Implementación completa en **MariaDB 11.x** con migraciones, seeders, pruebas
de seguridad (SQL Injection), reporte de auditoría y diagramas ERD.

---

## 1. Arquitectura de carpetas

```
.
├── docker-compose.yml          Orquestación local MariaDB + phpMyAdmin
├── .env.example                Variables de entorno (NUNCA usar en producción)
├── inventario_ti.dbml          Esquema fuente (DBML)
│
├── database/
│   ├── schema.sql              DDL canónico ejecutable (todo en uno)
│   └── 00_bootstrap.sql        Creación de BD, usuarios y privilegios mínimos
│
├── migrations/                 Migraciones secuenciales (estilo Flyway)
│   ├── V001__catalogos_estado.sql
│   ├── V002__organizacion_usuarios.sql
│   ├── V003__inventario_equipos.sql
│   ├── V004__antivirus.sql
│   ├── V005__correos_licencias_fileserver.sql
│   ├── V006__wifi_vpn.sql
│   ├── V007__red_fisica_logica.sql
│   ├── V100__indexes.sql       Índices adicionales de rendimiento
│   ├── V200__foreign_keys.sql  FKs separadas (orden controlado)
│   ├── V300__alters.sql        Alteraciones: soft-delete, auditoría, CHECKs
│   └── V400__seeders.sql       Datos semilla de catálogos
│
├── seeders/
│   └── catalogos.sql           Datos de catálogos (idempotente)
│
├── security-tests/
│   ├── 01_sql_injection_classic.sql
│   ├── 02_union_injection.sql
│   ├── 03_boolean_injection.sql
│   ├── 04_time_based_injection.sql
│   ├── 05_error_based_injection.sql
│   ├── 06_authentication_bypass.sql
│   ├── 07_parameter_tampering.sql
│   ├── 08_like_order_limit.sql
│   ├── 09_stored_procedures_test.sql
│   └── 10_hardening_validation.sql
│
├── reports/
│   ├── SECURITY_AUDIT_REPORT.md   Reporte ejecutivo de auditoría
│   └── SCORES.md                  Score final (seguridad, rendimiento, etc.)
│
└── diagrams/
    ├── erd.mmd                 Diagrama entidad-relación completo (Mermaid)
    ├── vulnerable_points.mmd   Mapa de superficies de ataque detectadas
    └── final_secured.mmd       Estado final endurecido
```

---

## 2. Requisitos

- Docker Desktop ≥ 4.x (o Docker Engine + Compose v2)
- 1 GB de RAM disponible
- Puerto `3307` libre (mapeado para no chocar con MariaDB local)

---

## 3. Ejecución local — paso a paso

```powershell
# 1. Clonar/situarse en el directorio del proyecto
cd "c:\Users\snietocc\Desktop\base de datos"

# 2. Copiar variables de entorno
Copy-Item .env.example .env

# 3. Levantar la base de datos
docker compose up -d

# 4. Esperar a que MariaDB esté listo (healthcheck)
docker compose ps

# 5. Aplicar migraciones en orden
Get-ChildItem migrations\V*.sql | Sort-Object Name | ForEach-Object {
    Write-Host "Ejecutando $($_.Name)..."
    docker exec -i inventario_mariadb mariadb -u root -prootpass inventario_ti < $_.FullName
}

# 6. (Opcional) Cargar seeders
docker exec -i inventario_mariadb mariadb -u root -prootpass inventario_ti < seeders\catalogos.sql

# 7. Verificación
docker exec -it inventario_mariadb mariadb -u inventario_app -papppass inventario_ti -e "SHOW TABLES;"
```

### Atajo (todo en uno)

```powershell
docker exec -i inventario_mariadb mariadb -u root -prootpass inventario_ti < database\schema.sql
```

---

## 4. Pruebas de seguridad

```powershell
# Ejecutar cada test de inyección (usa el usuario "inventario_app" con privilegios limitados)
Get-ChildItem security-tests\*.sql | Sort-Object Name | ForEach-Object {
    Write-Host "`n=== $($_.Name) ===" -ForegroundColor Cyan
    docker exec -i inventario_mariadb mariadb -u inventario_app -papppass inventario_ti < $_.FullName
}
```

El reporte final se encuentra en [reports/SECURITY_AUDIT_REPORT.md](reports/SECURITY_AUDIT_REPORT.md).

---

## 5. Decisiones de diseño relevantes (correcciones al esquema original)

Durante la auditoría se detectaron y corrigieron las siguientes malas prácticas
del esquema DBML original. Cada corrección está documentada en
[reports/SECURITY_AUDIT_REPORT.md](reports/SECURITY_AUDIT_REPORT.md) sección 4.

| # | Hallazgo | Corrección aplicada |
|---|----------|---------------------|
| 1 | Ausencia de `created_at`/`updated_at` en tablas operativas | Añadidos en V300 con `DEFAULT CURRENT_TIMESTAMP` |
| 2 | Sin soft-delete a pesar de manejar histórico de personas | `deleted_at DATETIME NULL` en tablas críticas |
| 3 | `boolean` en MariaDB es alias de `TINYINT(1)` — explícito | Tipos normalizados a `TINYINT(1) UNSIGNED` |
| 4 | `varchar(20)` para MAC sin formato controlado | `CHAR(17)` + `CHECK` con regex de MAC |
| 5 | Falta de `ON DELETE` / `ON UPDATE` en FKs | Política explícita por tabla (RESTRICT por defecto) |
| 6 | Charset/collation no definidos | `utf8mb4` + `utf8mb4_unicode_ci` global |
| 7 | Sin engine declarado | `InnoDB` explícito (transaccional, FKs) |
| 8 | Usuario único `root` para la app | Usuarios separados: `inventario_app`, `inventario_ro`, `inventario_audit` |
| 9 | Sin tabla de auditoría | `audit_log` en V300 + triggers en tablas sensibles |
| 10 | Cédula `varchar(20)` sin CHECK | `CHECK (cedula_usuario REGEXP '^[0-9A-Z\\-]{4,20}$')` |

---

## 6. Comandos útiles

```powershell
# Logs
docker compose logs -f mariadb

# Shell SQL como root
docker exec -it inventario_mariadb mariadb -u root -prootpass inventario_ti

# Shell SQL como app (privilegios limitados)
docker exec -it inventario_mariadb mariadb -u inventario_app -papppass inventario_ti

# Backup
docker exec inventario_mariadb mariadb-dump -u root -prootpass --routines --triggers --single-transaction inventario_ti > backup.sql

# Restaurar
docker exec -i inventario_mariadb mariadb -u root -prootpass inventario_ti < backup.sql

# Destruir todo (¡ojo!)
docker compose down -v
```

---

## 7. Soporte y versionado

- **MariaDB target**: 11.4 LTS (probado también en 10.11 LTS)
- **Charset**: `utf8mb4` / `utf8mb4_unicode_ci`
- **Engine**: `InnoDB`
- **SQL Mode recomendado**: `STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION`
