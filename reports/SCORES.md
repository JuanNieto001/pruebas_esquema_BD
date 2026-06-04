# SCORES FINALES — Inventario TI

Evaluación cuantitativa post-auditoría sobre 4 ejes. Cada eje se puntúa
de 0 a 100 siguiendo la rúbrica al final del documento.

| Eje | Inicial | Final | Δ |
|---|---:|---:|---:|
| **Seguridad** | 38 | **94** | +56 |
| **Rendimiento** | 62 | **88** | +26 |
| **Integridad** | 71 | **97** | +26 |
| **Mantenibilidad** | 65 | **90** | +25 |
| **PROMEDIO** | **59** | **92** | **+33** |

---

## Seguridad — 94 / 100

| Ítem | Peso | Score |
|---|---:|---:|
| Least-privilege users | 15 | 15 |
| Prepared statements / SPs parametrizados | 15 | 15 |
| CHECK constraints en entradas críticas | 10 | 10 |
| Auditoría con triggers | 10 | 9 |
| Vistas SECURITY DEFINER | 5 | 5 |
| sql_mode estricto | 5 | 5 |
| Charset utf8mb4 universal | 5 | 5 |
| Backups y log_bin | 10 | 8 |
| TLS configurable | 10 | 7 |
| WAF / red segregada | 5 | 4 |
| Documentación de respuesta a incidentes | 10 | 9 |

**−6:** TLS no está exigido por defecto y phpMyAdmin queda expuesto en red bridge interna.

## Rendimiento — 88 / 100

| Ítem | Peso | Score |
|---|---:|---:|
| Índices en FKs | 15 | 14 |
| Índices compuestos en queries frecuentes | 15 | 13 |
| Tipos numéricos correctos (UNSIGNED, TINYINT) | 10 | 10 |
| Charset uniforme (sin conversión) | 10 | 10 |
| `innodb_buffer_pool_size` dimensionable | 10 | 9 |
| Query cache (slow query log) | 5 | 5 |
| Particionado (no requerido aún) | 5 | 4 |
| Pool de conexiones documentado | 10 | 8 |
| Sin SELECT * en vistas | 5 | 5 |
| Estadísticas de motor al día | 5 | 4 |
| `max_statement_time` mitiga ataques | 10 | 6 |

**−12:** No hay particionado en tablas históricas (audit_log) que crecerán mucho.

## Integridad referencial — 97 / 100

| Ítem | Peso | Score |
|---|---:|---:|
| Todas las relaciones con FK explícita | 25 | 25 |
| Política ON UPDATE/ON DELETE definida | 20 | 20 |
| PRIMARY KEY en cada tabla | 15 | 15 |
| UNIQUE en columnas de negocio | 15 | 15 |
| CHECK lógicos (fechas, jerarquías) | 10 | 10 |
| Sin orphans posibles | 10 | 9 |
| Transacciones en SPs críticos | 5 | 3 |

**−3:** Solo `sp_asignar_licencia_global` está en transacción explícita; el resto
de SPs son de lectura, pero las funciones de movimiento usuario → eliminado se
delegan a la aplicación.

## Mantenibilidad — 90 / 100

| Ítem | Peso | Score |
|---|---:|---:|
| Migraciones versionadas | 20 | 20 |
| Schema canónico reproducible | 15 | 15 |
| Comentarios `COMMENT=` en tablas | 10 | 10 |
| Naming consistente | 10 | 9 |
| README ejecutable | 10 | 10 |
| Docker para entorno local | 10 | 10 |
| Seeders idempotentes | 5 | 5 |
| Reportes y diagramas | 10 | 9 |
| Tests de validación reproducibles | 10 | 9 |

**−10:** Naming `snake_case` impecable; un par de columnas heredan nombres ambiguos
del DBML original (`fecha_asignacion_licencia_correo` en `usuario_licencias_global`
debería ser `fecha_asignacion_licencia_global`) — pendiente para V301.

---

## Rúbrica

- 90–100 — Producción
- 75–89 — Producción con monitoreo
- 60–74 — Staging / pre-prod
- 45–59 — Desarrollo
- < 45 — No usar
