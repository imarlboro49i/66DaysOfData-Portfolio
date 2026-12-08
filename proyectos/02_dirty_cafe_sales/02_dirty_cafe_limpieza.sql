-- ============================================================================
-- PROYECTO 02: DIRTY CAFE SALES
-- SCRIPT 02: Pipeline de Limpieza e Imputación (02_dirty_cafe_limpieza.sql)
-- MOTOR: SQLite (DBeaver)
-- OBJETIVO: Estandarizar anomalías textuales, rescatar valores mediante reglas
--           de negocio (mapa de precios y aritmética) y generar la tabla
--           analítica clean_cafe_sales.
-- ============================================================================

-- Reiniciar tabla limpia si el script se vuelve a ejecutar
DROP TABLE IF EXISTS clean_cafe_sales;

CREATE TABLE clean_cafe_sales AS
WITH 
-- ----------------------------------------------------------------------------
-- PASO 1: ESTANDARIZACIÓN DE TEXTO Y CONVERSIÓN DE ANOMALÍAS A NULL
-- Limpia espacios/saltos de línea (\r) y convierte 'ERROR', 'UNKNOWN' o vacíos
-- en NULL reales para poder operarlos de forma segura.
-- ----------------------------------------------------------------------------
paso_1_estandarizado AS (
    SELECT
        REPLACE(TRIM(dcs."Transaction ID"), CHAR(13), '') AS transaction_id,
        
        CASE 
            WHEN REPLACE(TRIM(dcs.Item), CHAR(13), '') IN ('', 'ERROR', 'UNKNOWN') OR dcs.Item IS NULL THEN NULL
            ELSE REPLACE(TRIM(dcs.Item), CHAR(13), '')
        END AS item_raw,
        
        CASE 
            WHEN REPLACE(TRIM(dcs.Quantity), CHAR(13), '') IN ('', 'ERROR', 'UNKNOWN') OR dcs.Quantity IS NULL THEN NULL
            ELSE CAST(REPLACE(TRIM(dcs.Quantity), CHAR(13), '') AS INTEGER)
        END AS qty_raw,
        
        CASE 
            WHEN REPLACE(TRIM(dcs."Price Per Unit"), CHAR(13), '') IN ('', 'ERROR', 'UNKNOWN') OR dcs."Price Per Unit" IS NULL THEN NULL
            ELSE CAST(REPLACE(TRIM(dcs."Price Per Unit"), CHAR(13), '') AS REAL)
        END AS price_raw,
        
        CASE 
            WHEN REPLACE(TRIM(dcs."Total Spent"), CHAR(13), '') IN ('', 'ERROR', 'UNKNOWN') OR dcs."Total Spent" IS NULL THEN NULL
            ELSE CAST(REPLACE(TRIM(dcs."Total Spent"), CHAR(13), '') AS REAL)
        END AS total_raw,
        
        CASE 
            WHEN REPLACE(TRIM(dcs."Payment Method"), CHAR(13), '') IN ('', 'ERROR', 'UNKNOWN') OR dcs."Payment Method" IS NULL THEN 'Unknown'
            ELSE REPLACE(TRIM(dcs."Payment Method"), CHAR(13), '')
        END AS payment_method,
        
        CASE 
            WHEN REPLACE(TRIM(dcs.Location), CHAR(13), '') IN ('', 'ERROR', 'UNKNOWN') OR dcs.Location IS NULL THEN 'Unknown'
            ELSE REPLACE(TRIM(dcs.Location), CHAR(13), '')
        END AS location,
        
        CASE 
            WHEN REPLACE(TRIM(dcs."Transaction Date"), CHAR(13), '') IN ('', 'ERROR', 'UNKNOWN') OR dcs."Transaction Date" IS NULL THEN NULL
            ELSE REPLACE(TRIM(dcs."Transaction Date"), CHAR(13), '')
        END AS transaction_date
    FROM dirty_cafe_sales dcs
),

-- ----------------------------------------------------------------------------
-- PASO 2: PRIMER RESCATE DE PRECIO UNITARIO (SI FALTA PRICE, PERO TENEMOS ITEM O TOTAL/QTY)
-- Prioridad A: Asignar precio desde la tabla maestra del menú si conocemos el Item.
-- Prioridad B: Calcular Total / Quantity si ambos existen.
-- ----------------------------------------------------------------------------
paso_2_rescate_precio AS (
    SELECT
        transaction_id,
        item_raw,
        qty_raw,
        COALESCE(
            price_raw,
            CASE item_raw
                WHEN 'Cookie'   THEN 1.0
                WHEN 'Tea'      THEN 1.5
                WHEN 'Coffee'   THEN 2.0
                WHEN 'Cake'     THEN 3.0
                WHEN 'Juice'    THEN 3.0
                WHEN 'Sandwich' THEN 4.0
                WHEN 'Smoothie' THEN 4.0
                WHEN 'Salad'    THEN 5.0
                ELSE NULL
            END,
            CASE 
                WHEN total_raw IS NOT NULL AND qty_raw IS NOT NULL AND qty_raw > 0 
                THEN ROUND(total_raw / qty_raw, 2)
                ELSE NULL
            END
        ) AS price_clean,
        total_raw,
        payment_method,
        location,
        transaction_date
    FROM paso_1_estandarizado
),

-- ----------------------------------------------------------------------------
-- PASO 3: RESCATE BIDIRECCIONAL DE ITEM Y CÁLCULO DE QUANTITY / TOTAL SPENT
-- - Si falta Item pero el precio recuperado es ÚNICO (1.0, 1.5, 2.0, 5.0), se imputa.
-- - Si el precio es compartido (3.0 o 4.0) o sigue NULL, se etiqueta como 'Unknown'.
-- - Se completan Quantity y Total Spent usando la identidad Total = Qty * Price.
-- ----------------------------------------------------------------------------
paso_3_imputacion_final AS (
    SELECT
        transaction_id,
        
        COALESCE(
            item_raw,
            CASE price_clean
                WHEN 1.0 THEN 'Cookie'
                WHEN 1.5 THEN 'Tea'
                WHEN 2.0 THEN 'Coffee'
                WHEN 5.0 THEN 'Salad'
                ELSE 'Unknown'
            END
        ) AS item,
        
        COALESCE(
            qty_raw,
            CASE 
                WHEN total_raw IS NOT NULL AND price_clean IS NOT NULL AND price_clean > 0 
                THEN CAST(ROUND(total_raw / price_clean, 0) AS INTEGER)
                ELSE NULL
            END
        ) AS quantity,
        
        price_clean AS price_per_unit,
        
        COALESCE(
            total_raw,
            CASE 
                WHEN qty_raw IS NOT NULL AND price_clean IS NOT NULL 
                THEN ROUND(qty_raw * price_clean, 2)
                ELSE NULL
            END
        ) AS total_spent,
        
        payment_method,
        location,
        transaction_date
    FROM paso_2_rescate_precio
)

-- Selección final para poblar clean_cafe_sales
SELECT *
FROM paso_3_imputacion_final;


-- ============================================================================
-- 4. AUDITORÍA POST-LIMPIEZA (VALIDACIÓN DEL RESULTADO)
-- ============================================================================

-- 4.1 Verificar total de filas y nulos residuales (filas donde faltaban 2+ variables)
SELECT 
    COUNT(*) AS total_filas_limpias,
    SUM(CASE WHEN item = 'Unknown' THEN 1 ELSE 0 END) AS items_unknown,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS qty_null_residual,
    SUM(CASE WHEN price_per_unit IS NULL THEN 1 ELSE 0 END) AS price_null_residual,
    SUM(CASE WHEN total_spent IS NULL THEN 1 ELSE 0 END) AS total_null_residual,
    SUM(CASE WHEN transaction_date IS NULL THEN 1 ELSE 0 END) AS fechas_null
FROM clean_cafe_sales;

-- 4.2 Verificar 0 inconsistencias aritméticas en la tabla final
SELECT COUNT(*) AS errores_aritmeticos_post_limpieza
FROM clean_cafe_sales
WHERE quantity IS NOT NULL 
  AND price_per_unit IS NOT NULL 
  AND total_spent IS NOT NULL
  AND ABS((quantity * price_per_unit) - total_spent) > 0.01;