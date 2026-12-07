--Verificacion de duplicados
SELECT 
	COUNT(*) AS total_filas,
	COUNT(DISTINCT TRIM(dcs."Transaction ID" )) AS transacciones_unicas
FROM dirty_cafe_sales dcs;

--Auditoria item
SELECT 
	COALESCE(TRIM(item), 'NULL_REAL') AS item_valor,
	count(*) AS total_filas
FROM dirty_cafe_sales dcs
GROUP BY item_valor
ORDER BY total_filas DESC;

--Auditoria payment_method
SELECT 
	COALESCE(TRIM(dcs."Payment Method" ),'NULL_REAL') AS payment_method_valor,
	COUNT(*) AS total_filas
FROM dirty_cafe_sales dcs 
GROUP BY payment_method_valor 
order by total_filas DESC;

--Auditoria location
SELECT 
	COALESCE(TRIM(dcs.Location ), 'NULL_REAL') AS location_value,
	COUNT(*) AS total_filas
FROM dirty_cafe_sales dcs 
GROUP BY location_value 
ORDER BY total_filas DESC;

--Auditoria fecha
SELECT 
	COALESCE(TRIM(dcs."Transaction Date"  ), 'NULL_REAL') AS date,
	COUNT(*) AS total_filas
FROM dirty_cafe_sales dcs 
GROUP BY date  
ORDER BY total_filas DESC;

--Auditoria columnas numericas
SELECT
	count(*) AS total_filas,
	SUM(CASE WHEN TRIM(quantity) IN ('', 'ERROR','UNKNOWN') OR quantity IS NULL THEN 1 ELSE 0 END) AS qty_errors,
	SUM(CASE WHEN TRIM(dcs."Price Per Unit" ) IN ('','ERROR','UNKNOWN') OR dcs."Price Per Unit" IS NULL THEN 1 ELSE 0 END ) AS price_errors,
	SUM(CASE WHEN TRIM(dcs."Total Spent") IN ('','ERROR','UNKNOWN') OR dcs."Total Spent" IS NULL THEN 1 ELSE 0 END ) AS total_erros
FROM dirty_cafe_sales dcs ;
	--RESULTADOS AUDITORÍA COLUMNAS NUMERICAS:
	-- Total filas: 10,000 | qty_errors: 479 | price_errors: 533 | total_errors: 502

--Verificacion de errores en filas completas
SELECT 
    dcs."Transaction ID",
    CAST(dcs.Quantity AS REAL) AS qty,
    CAST(dcs."Price Per Unit" AS REAL) AS price,
    CAST(dcs."Total Spent" AS REAL) AS total_registrado,
    ROUND(CAST(dcs.Quantity AS REAL) * CAST(dcs."Price Per Unit" AS REAL), 2) AS total_calculado
FROM dirty_cafe_sales dcs
WHERE TRIM(dcs.Quantity) NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs.Quantity IS NOT NULL
  AND TRIM(dcs."Price Per Unit") NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs."Price Per Unit" IS NOT NULL
  AND TRIM(dcs."Total Spent") NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs."Total Spent" IS NOT NULL
  AND ABS((CAST(dcs.Quantity AS REAL) * CAST(dcs."Price Per Unit" AS REAL)) - CAST(dcs."Total Spent" AS REAL)) > 0.01;

-- min y max en registros limpios
SELECT 
    MIN(CAST(dcs.Quantity AS REAL)) AS min_qty,
    MAX(CAST(dcs.Quantity AS REAL)) AS max_qty,
    MIN(CAST(dcs."Price Per Unit" AS REAL)) AS min_price,
    MAX(CAST(dcs."Price Per Unit" AS REAL)) AS max_price,
    MIN(CAST(dcs."Total Spent" AS REAL)) AS min_total,
    MAX(CAST(dcs."Total Spent" AS REAL)) AS max_total
FROM dirty_cafe_sales dcs
WHERE TRIM(dcs.Quantity) NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs.Quantity IS NOT NULL
  AND TRIM(dcs."Price Per Unit") NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs."Price Per Unit" IS NOT NULL
  AND TRIM(dcs."Total Spent") NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs."Total Spent" IS NOT NULL;

--Filas rescatables matematicamente
WITH estado_vars AS (
	SELECT 
		CASE WHEN TRIM(dcs.Quantity ) NOT IN ('','ERROR','UNKNOWN') AND dcs.Quantity IS NOT NULL THEN 1 ELSE 0 END AS qty_clean,
		CASE WHEN TRIM(dcs."Price Per Unit" ) NOT IN ('','ERROR','UNKNOWN') AND dcs."Price Per Unit" IS NOT NULL THEN 1 ELSE 0 END AS price_clean,
		CASE WHEN TRIM(dcs."Total Spent" ) NOT IN ('','ERROR','UNKNOWN') AND dcs."Total Spent" IS NOT NULL THEN 1 ELSE 0 END AS total_clean
	FROM dirty_cafe_sales dcs
)
SELECT 
	qty_clean,
	price_clean,
	total_clean,
	COUNT(*) AS total_filas,
	CASE 
		WHEN (qty_clean + price_clean + total_clean) = 3 THEN 'Completa'
		WHEN (qty_clean + price_clean + total_clean) = 2 THEN 'Rescatable'
		ELSE 'Faltan 2+ variables'
	END AS diagnostico
FROM estado_vars 
GROUP BY qty_clean, price_clean, total_clean
ORDER BY total_filas DESC;

--Tabla maestra de precios
SELECT DISTINCT
	TRIM(dcs.Item) AS producto,
	CAST(TRIM(dcs."Price Per Unit") AS REAL) AS precio_unidad
FROM dirty_cafe_sales dcs
WHERE TRIM(dcs.Item) NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs.Item IS NOT NULL
  AND TRIM(dcs."Price Per Unit") NOT IN ('', 'ERROR', 'UNKNOWN') AND dcs."Price Per Unit" IS NOT NULL
ORDER BY precio_unidad ASC, producto ASC;
	-- RESULTADOS MAPA DE PRECIOS:
	-- Precios ÚNICOS (imputables): Coffee ($2.0), Tea ($1.5), Cookie ($1.0), Salad ($5.0)
	-- Precios COMPARTIDOS (no imputables por precio): Cake ($3.0) y Juice ($3.0) | Sandwich ($4.0) y Smoothie ($4.0)