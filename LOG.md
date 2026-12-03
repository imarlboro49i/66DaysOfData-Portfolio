# 📓 Bitácora Diaria — #66DaysOfData

Registro conciso de ejecución diaria, entregables técnicos y hallazgos de negocio.

---

### Día 01 — Jueves, 3 de diciembre de 2026
* **Foco del día:** Fundamentos de Python 1 + Auditoría SQL de cumplimiento SLA (*LogiCarga B2B*).
* **Lo que construí:** Script SQL en DBeaver/SQLite (`01_logicarga_auditoria_sla.sql`) con limpieza de cadenas (`TRIM`, `REPLACE`, `UPPER`), neutralización de nulos y anomalías (`CASE WHEN` + `CAST`) y agregación modular con CTE (`WITH` + `GROUP BY`).
* **Hallazgo clave de negocio:** Se replicó en SQL el contraste de cumplimiento SLA entre transportistas (**ANDESEXPRESS: 88.89 %** vs. **CARGOSUR: 0.00 %**), aislando 4 guías no entregadas (incluyendo un código de error `999` en la guía `G-515`) para evitar sesgos en los tiempos promedio reales.
* **Bloqueo superado:** Diferencias de sintaxis entre BigQuery (`SAFE_CAST`, `FLOAT64`) y SQLite (`CAST`, `REAL`) + verificación de esquema de columnas con `PRAGMA table_info`.