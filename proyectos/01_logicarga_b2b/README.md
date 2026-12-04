# Auditoría Operativa y Financiera de SLA — LogiCarga B2B

## 📌 Contexto y Objetivo de Negocio
LogiCarga B2B enfrentaba pérdida de margen y reclamos por demoras en entregas sin visibilidad clara por transportista. El objetivo de este análisis fue auditar la base de operaciones en **SQL (SQLite/DBeaver)**, depurar registros corruptos y cuantificar el **cumplimiento de SLA** junto con el **flete en riesgo (USD)** por operador.

## 🧹 Limpieza y Reglas de Calidad de Datos
* **Estandarización:** Normalización de texto (`UPPER`, `TRIM`, `REPLACE`) en nombres de transportistas, estados de envío y limpieza de unidades monetarias (`USD`) para cálculos numéricos.
* **Control de Sesgos:** Se aislaron registros con códigos de error (`999`), valores nulos/`N/A`, cancelaciones y órdenes `EN TRANSITO`, evaluando únicamente el universo de **20 envíos entregados auditables**.

## 📊 Hallazgos Clave
* **SLA Global de la Operación:** **40,00 %** (8 de 20 envíos entregados dentro del plazo prometido).
* **TRANSRAPIDO:** Líder operativo con **88,89 %** de cumplimiento SLA y mínima exposición financiera en flete vencido.
* **CARGOSUR y ANDESEXPRESS:** **0,00 %** de cumplimiento SLA en entregas auditables; el 100 % de su facturación evaluada quedó clasificada como **flete en riesgo** por incumplimiento de tiempos.

### Evidencia Visual
![Cumplimiento SLA por Transportista](01_cumplimiento_sla_transportista.png)
![Flete Total vs. Flete en Riesgo](02_flete_total_vs_riesgo.png)

## 💡 Recomendaciones Accionables
1. **Consolidación de volumen:** Reasignar rutas críticas B2B hacia **TRANSRAPIDO** y negociar tarifas preferenciales por volumen.
2. **Plan de choque y penalizaciones:** Auditar los cuellos de botella de despacho de **CARGOSUR** y **ANDESEXPRESS**, aplicando cláusulas de penalización por incumplimiento de SLA o evaluando su reemplazo.