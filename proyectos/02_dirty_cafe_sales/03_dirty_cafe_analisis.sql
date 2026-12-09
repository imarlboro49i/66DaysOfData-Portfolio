-- ============================================================================
-- PROYECTO 02: DIRTY CAFE SALES
-- SCRIPT 03: Análisis Exploratorio de Negocio (03_dirty_cafe_analisis.sql)
-- MOTOR: SQLite (DBeaver)
-- TABLA FUENTE: clean_cafe_sales
-- OBJETIVO: Responder preguntas clave de negocio sobre facturación, mezcla de
--           productos, canales de venta, métodos de pago y estacionalidad.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. KPIs GENERALES DEL NEGOCIO (BASE: 9,977 TRANSACCIONES CON INGRESO VÁLIDO)
-- ----------------------------------------------------------------------------
SELECT 
    COUNT(*) AS total_transacciones_validas,
    SUM(quantity) AS total_unidades_vendidas,
    ROUND(SUM(total_spent), 2) AS ingresos_totales,
    ROUND(AVG(total_spent), 2) AS ticket_promedio,
    ROUND(AVG(quantity), 2) AS unidades_promedio_por_ticket
FROM clean_cafe_sales
WHERE total_spent IS NOT NULL;
--|total_transacciones_validas|total_unidades_vendidas|ingresos_totales|ticket_promedio|unidades_promedio_por_ticket|
--|---------------------------|-----------------------|----------------|---------------|----------------------------|
--|9.977                      |30.170                 |89.096          |8,93           |3,02                        |


-- ----------------------------------------------------------------------------
-- 2. RENDIMIENTO POR PRODUCTO (FACTURACIÓN, VOLUMEN Y PARTICIPACIÓN %)
-- Incluye 'Unknown' para transparentar el impacto de los precios compartidos
-- ($3.0 Cake/Juice y $4.0 Sandwich/Smoothie) sin distorsionar el total.
-- ----------------------------------------------------------------------------
SELECT 
    item AS producto,
    MAX(price_per_unit) AS precio_unitario_max,
    COUNT(*) AS num_transacciones,
    SUM(quantity) AS unidades_vendidas,
    ROUND(SUM(total_spent), 2) AS ingresos_totales,
    ROUND(SUM(total_spent) * 100.0 / (SELECT SUM(total_spent) FROM clean_cafe_sales WHERE total_spent IS NOT NULL), 2) AS pct_ingresos,
    ROUND(AVG(total_spent), 2) AS ticket_promedio
FROM clean_cafe_sales
WHERE total_spent IS NOT NULL
GROUP BY item
ORDER BY ingresos_totales DESC;
--|producto|precio_unitario_max|num_transacciones|unidades_vendidas|ingresos_totales|pct_ingresos|ticket_promedio|
--|--------|-------------------|-----------------|-----------------|----------------|------------|---------------|
--|Salad   |5                  |1.270            |3.819            |19.095          |21,43       |15,04          |
--|Sandwich|4                  |1.127            |3.429            |13.716          |15,39       |12,17          |
--|Smoothie|4                  |1.094            |3.336            |13.344          |14,98       |12,2           |
--|Juice   |3                  |1.168            |3.505            |10.515          |11,8        |9              |
--|Cake    |3                  |1.138            |3.468            |10.404          |11,68       |9,14           |
--|Coffee  |2                  |1.286            |3.904            |7.808           |8,76        |6,07           |
--|Tea     |1,5                |1.206            |3.650            |5.475           |6,15        |4,54           |
--|Unknown |4                  |477              |1.461            |5.141           |5,77        |10,78          |
--|Cookie  |1                  |1.211            |3.598            |3.598           |4,04        |2,97           |


-- ----------------------------------------------------------------------------
-- 3. ANÁLISIS DE CANALES DE VENTA (IN-STORE VS. TAKEAWAY)
-- ----------------------------------------------------------------------------
SELECT 
    location AS canal_venta,
    COUNT(*) AS num_transacciones,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM clean_cafe_sales WHERE total_spent IS NOT NULL), 2) AS pct_transacciones,
    SUM(quantity) AS unidades_vendidas,
    ROUND(SUM(total_spent), 2) AS ingresos_totales,
    ROUND(AVG(total_spent), 2) AS ticket_promedio
FROM clean_cafe_sales
WHERE total_spent IS NOT NULL
GROUP BY location
ORDER BY ingresos_totales DESC;
--|canal_venta|num_transacciones|pct_transacciones|unidades_vendidas|ingresos_totales|ticket_promedio|
--|-----------|-----------------|-----------------|-----------------|----------------|---------------|
--|Unknown    |3.953            |39,62            |11.895           |35.369,5        |8,95           |
--|In-store   |3.008            |30,15            |9.131            |27.174          |9,03           |
--|Takeaway   |3.016            |30,23            |9.144            |26.552,5        |8,8            |


-- ----------------------------------------------------------------------------
-- 4. PREFERENCIA DE MÉTODOS DE PAGO
-- ----------------------------------------------------------------------------
SELECT 
    payment_method AS metodo_pago,
    COUNT(*) AS num_transacciones,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM clean_cafe_sales WHERE total_spent IS NOT NULL), 2) AS pct_transacciones,
    ROUND(SUM(total_spent), 2) AS ingresos_totales,
    ROUND(AVG(total_spent), 2) AS ticket_promedio
FROM clean_cafe_sales
WHERE total_spent IS NOT NULL
GROUP BY payment_method
ORDER BY ingresos_totales DESC;
--|metodo_pago   |num_transacciones|pct_transacciones|ingresos_totales|ticket_promedio|
--|--------------|-----------------|-----------------|----------------|---------------|
--|Unknown       |3.169            |31,76            |27.813,5        |8,78           |
--|Credit Card   |2.269            |22,74            |20.466          |9,02           |
--|Digital Wallet|2.285            |22,9             |20.414          |8,93           |
--|Cash          |2.254            |22,59            |20.402,5        |9,05           |



-- ----------------------------------------------------------------------------
-- 5. EVOLUCIÓN MENSUAL DE VENTAS (ESTACIONALIDAD)
-- Filtra fechas nulas (460 registros) para no distorsionar la serie temporal.
-- ----------------------------------------------------------------------------
SELECT 
    STRFTIME('%Y-%m', transaction_date) AS anio_mes,
    COUNT(*) AS num_transacciones,
    SUM(quantity) AS unidades_vendidas,
    ROUND(SUM(total_spent), 2) AS ingresos_mensuales,
    ROUND(AVG(total_spent), 2) AS ticket_promedio
FROM clean_cafe_sales
WHERE total_spent IS NOT NULL 
  AND transaction_date IS NOT NULL
GROUP BY anio_mes
ORDER BY anio_mes ASC;
--|anio_mes|num_transacciones|unidades_vendidas|ingresos_mensuales|ticket_promedio|
--|--------|-----------------|-----------------|------------------|---------------|
--|2023-01 |815              |2.448            |7.254             |8,9            |
--|2023-02 |726              |2.253            |6.644             |9,15           |
--|2023-03 |826              |2.470            |7.216             |8,74           |
--|2023-04 |771              |2.373            |7.179             |9,31           |
--|2023-05 |773              |2.332            |6.957,5           |9              |
--|2023-06 |817              |2.461            |7.353             |9              |
--|2023-07 |789              |2.337            |6.877,5           |8,72           |
--|2023-08 |802              |2.410            |7.112,5           |8,87           |
--|2023-09 |786              |2.358            |6.871             |8,74           |
--|2023-10 |837              |2.539            |7.314             |8,74           |
--|2023-11 |784              |2.342            |6.967             |8,89           |
--|2023-12 |791              |2.421            |7.177             |9,07           |


-- ----------------------------------------------------------------------------
-- 6. DEMANDA POR DÍA DE LA SEMANA
-- STRFTIME('%w'): 0 = Domingo, 1 = Lunes, ..., 6 = Sábado
-- ----------------------------------------------------------------------------
SELECT 
    CASE STRFTIME('%w', transaction_date)
        WHEN '0' THEN '7. Domingo'
        WHEN '1' THEN '1. Lunes'
        WHEN '2' THEN '2. Martes'
        WHEN '3' THEN '3. Miércoles'
        WHEN '4' THEN '4. Jueves'
        WHEN '5' THEN '5. Viernes'
        WHEN '6' THEN '6. Sábado'
    END AS dia_semana,
    COUNT(*) AS num_transacciones,
    ROUND(SUM(total_spent), 2) AS ingresos_totales,
    ROUND(AVG(total_spent), 2) AS ticket_promedio
FROM clean_cafe_sales
WHERE total_spent IS NOT NULL 
  AND transaction_date IS NOT NULL
GROUP BY dia_semana
ORDER BY dia_semana ASC;
--|dia_semana  |num_transacciones|ingresos_totales|ticket_promedio|
--|------------|-----------------|----------------|---------------|
--|1. Lunes    |1.379            |12.140          |8,8            |
--|2. Martes   |1.308            |12.039,5        |9,2            |
--|3. Miércoles|1.339            |11.680,5        |8,72           |
--|4. Jueves   |1.376            |12.401,5        |9,01           |
--|5. Viernes  |1.383            |12.334          |8,92           |
--|6. Sábado   |1.354            |12.039,5        |8,89           |
--|7. Domingo  |1.378            |12.287,5        |8,92           |


-- ----------------------------------------------------------------------------
-- 7. MATRIZ CRUZADA: TOP PRODUCTOS POR CANAL DE VENTA (WINDOW FUNCTION)
-- Ranking de productos dentro de cada canal usando RANK().
-- ----------------------------------------------------------------------------
WITH ventas_canal_producto AS (
    SELECT 
        location AS canal_venta,
        item AS producto,
        COUNT(*) AS transacciones,
        ROUND(SUM(total_spent), 2) AS ingresos
    FROM clean_cafe_sales
    WHERE total_spent IS NOT NULL
      AND location <> 'Unknown'
      AND item <> 'Unknown'
    GROUP BY location, item
)
SELECT 
    canal_venta,
    RANK() OVER (PARTITION BY canal_venta ORDER BY ingresos DESC) AS ranking,
    producto,
    transacciones,
    ingresos
FROM ventas_canal_producto
ORDER BY canal_venta ASC, ranking ASC;
--|canal_venta|ranking|producto|transacciones|ingresos|
--|-----------|-------|--------|-------------|--------|
--|In-store   |1      |Salad   |404          |6.135   |
--|In-store   |2      |Sandwich|368          |4.508   |
--|In-store   |3      |Smoothie|321          |3.812   |
--|In-store   |4      |Juice   |361          |3.309   |
--|In-store   |5      |Cake    |321          |2.973   |
--|In-store   |6      |Coffee  |352          |2.156   |
--|In-store   |7      |Tea     |368          |1.704   |
--|In-store   |8      |Cookie  |371          |1.090   |
--|Takeaway   |1      |Salad   |378          |5.565   |
--|Takeaway   |2      |Sandwich|343          |4.216   |
--|Takeaway   |3      |Smoothie|303          |3.688   |
--|Takeaway   |4      |Cake    |343          |3.144   |
--|Takeaway   |5      |Juice   |339          |2.976   |
--|Takeaway   |6      |Coffee  |395          |2.430   |
--|Takeaway   |7      |Tea     |368          |1.657,5 |
--|Takeaway   |8      |Cookie  |402          |1.219   |
