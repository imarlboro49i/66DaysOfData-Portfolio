WITH datos_limpios AS (

	select
		guia,
		UPPER(TRIM(estado)) as estado_limpio,
		REPLACE(REPLACE(UPPER(TRIM(transportista)), '-', ''), ' ', '') AS transportista_limpio,
		CAST(REPLACE(TRIM(costo_flete),'USD', '') AS REAL) as flete_limpio,
		CAST(dias_prometidos AS INTEGER) AS dias_prometidos,
		CASE
			WHEN TRIM(dias_reales) IN ('', 'N/A', '999') OR UPPER(TRIM(estado)) != 'ENTREGADO'
				THEN NULL
			ELSE CAST(dias_reales AS INTEGER)
		END as dias_limpio
	FROM LogiCarga_B2B_Auditoria_SLA lcbbas
)
SELECT
	transportista_limpio,
	COUNT (*) as total_envios,
	COUNT (dias_limpio) as envios_entregados,
	ROUND(AVG(dias_limpio), 2) as promedio_dias_reales,
	ROUND(AVG(flete_limpio), 2) as flete_promedio_usd,
	ROUND(
	SUM(CASE WHEN dias_limpio <= dias_prometidos THEN 1 ELSE 0 END)*100.0 / COUNT(dias_limpio), 2
	) as porcentaje_cumplimiento_sla,
	SUM(flete_limpio ) as total_flete,
	ROUND(SUM(CASE WHEN dias_limpio > dias_prometidos AND estado_limpio = 'ENTREGADO' THEN flete_limpio ELSE 0 END),2) AS flete_en_riesgo
FROM datos_limpios
WHERE dias_limpio IS NOT NULL
GROUP BY transportista_limpio
order by porcentaje_cumplimiento_sla DESC

