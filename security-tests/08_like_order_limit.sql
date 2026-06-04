-- =====================================================================
-- 08 · INYECCIÓN EN LIKE / ORDER BY / LIMIT
-- =====================================================================
-- OBJETIVO: Estos tres puntos son CRÍTICOS porque MUCHAS apps los
-- concatenan dinámicamente "porque parecen seguros". Demostramos
-- cómo defenderse correctamente.
-- =====================================================================
USE inventario_ti;

-- ---------------------------------------------------------------------
-- A) LIKE — los comodines % y _ son metacaracteres
-- ---------------------------------------------------------------------
-- Búsqueda "todos los apellidos que empiezan con LO QUE ESCRIBA EL USUARIO".
-- VULNERABILIDAD: si el usuario escribe '%', recupera TODA la tabla.
-- Mitigación: ESCAPAR % y _ ANTES de concatenar al patrón.
SET @raw_search := 'gar%';                                  -- Búsqueda legítima
SET @safe_search := REPLACE(REPLACE(@raw_search, '%','\\%'),'_','\\_');
-- Ahora aplicamos los comodines manualmente:
PREPARE stmt FROM 'SELECT id_usuario, primer_apellido_usuario FROM usuarios WHERE primer_apellido_usuario LIKE CONCAT(?, ''%'') ESCAPE ''\\\\''';
EXECUTE stmt USING @safe_search;
DEALLOCATE PREPARE stmt;

-- Payload con metacaracteres:
SET @raw_search := '%%%%';   -- Atacante intenta recuperar todo
SET @safe_search := REPLACE(REPLACE(@raw_search, '%','\\%'),'_','\\_');
PREPARE stmt FROM 'SELECT id_usuario, primer_apellido_usuario FROM usuarios WHERE primer_apellido_usuario LIKE CONCAT(?, ''%'') ESCAPE ''\\\\''';
EXECUTE stmt USING @safe_search;   -- 0 filas: busca literalmente "%%%%"
DEALLOCATE PREPARE stmt;

-- ---------------------------------------------------------------------
-- B) ORDER BY — NO se puede parametrizar con ? (es un identificador)
-- ---------------------------------------------------------------------
-- VULNERABILIDAD: ORDER BY $col donde $col viene del cliente.
-- Atacante: $col = "1; DROP TABLE usuarios; --"
--
-- ÚNICA defensa correcta: ALLOW-LIST de columnas permitidas en la app.
-- Demo: simulamos en SQL puro lo que la aplicación debería hacer:

SET @col := 'primer_apellido_usuario';
-- Validación en la app (NO en SQL): solo permitir uno de un set conocido.
SELECT
  CASE WHEN @col IN ('id_usuario','primer_nombre_usuario','primer_apellido_usuario','cedula_usuario')
       THEN @col ELSE 'id_usuario' END AS col_segura;

-- Si pasa la allow-list, se ensambla la query y se ejecuta:
SET @sql := CONCAT('SELECT id_usuario, ', @col, ' FROM usuarios ORDER BY ', @col, ' ASC LIMIT 5');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------------------------------------------------------------
-- C) LIMIT / OFFSET — sí se pueden parametrizar (MariaDB 10.2+)
-- ---------------------------------------------------------------------
SET @pagina  := 1;
SET @por_pag := 10;
SET @ofs     := (@pagina - 1) * @por_pag;
PREPARE stmt FROM 'SELECT id_usuario, cedula_usuario FROM usuarios ORDER BY id_usuario LIMIT ? OFFSET ?';
EXECUTE stmt USING @por_pag, @ofs;
DEALLOCATE PREPARE stmt;

-- Si la app concatenara LIMIT como string, este payload sería peligroso:
--   LIMIT 10; DROP TABLE usuarios;
-- Con placeholders, MariaDB exige enteros: rechazaría cualquier string.

SELECT '08_like_order_limit.sql' AS test_completado;
