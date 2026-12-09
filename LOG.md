# 📓 Bitácora Diaria — #66DaysOfData

Registro conciso de ejecución diaria, entregables técnicos y hallazgos de negocio.

### Día 06 — Miércoles, 9 de diciembre de 2026
* **Python (*Fundamentos de Python 1*):** Continuación del currículo en Cisco Networking Academy con resolución de ejercicios prácticos en entorno local.
* **Proyecto 02 (*Dirty Cafe Sales* — SQLite / DBeaver) — Cierre de Proyecto:**
  * Ejecución y documentación completa del análisis exploratorio de negocio en `03_dirty_cafe_analisis.sql` (KPIs globales, rentabilidad por producto, canales de venta, métodos de pago, estacionalidad mensual/semanal y ranking por canal con `RANK()`).
  * Síntesis de métricas clave: **$89,096.00** en ingresos totales sobre `9,977` transacciones válidas (`30,170` unidades; ticket promedio de **$8.93**), identificando a **Salad** (**21.43 %** de ingresos), **Sandwich** (**15.39 %**) y **Smoothie** (**14.98 %**) como motores de facturación frente a **Coffee** como líder en volumen físico (`3,904` unidades).
  * Redacción y publicación del informe ejecutivo del proyecto en `proyectos/02_dirty_cafe_sales/README.md`.
* **Próximo paso:** Definir e iniciar el **Proyecto 03** del portafolio de datos.
---
### Día 05 — Martes, 8 de diciembre de 2026
* **Python (*Fundamentos de Python 1*):** Avance en los ejercicios prácticos de sintaxis, tipos de datos y lógica básica dentro del entorno local.
* **Proyecto 02 (*Dirty Cafe Sales* — SQLite / DBeaver):**
  * Creación, ejecución y documentación del pipeline de transformación `02_dirty_cafe_limpieza.sql` mediante CTEs encadenados para generar la tabla analítica `clean_cafe_sales` (`10,000` registros).
  * Recuperación matemática y por reglas de negocio del **99.94 %** de los precios unitarios (`9,994` válidos), **99.77 %** de las cantidades e ingresos (`9,977` registros completos) y **95.20 %** de los nombres de producto (`9,520` identificados; `480` preservados como `Unknown` por precio compartido sin sesgar la muestra).
  * Validación post-limpieza confirmada con **0 inconsistencias aritméticas** ($\text{Total Spent} = \text{Quantity} \times \text{Price Per Unit}$).
* **Próximo paso:** Desarrollar el análisis exploratorio de negocio en `03_dirty_cafe_analisis.sql` (ingresos por producto, estacionalidad mensual, métodos de pago y canales de venta).
---
### Día 04 — Lunes, 7 de diciembre de 2026
* **Python (*Fundamentos de Python 1*):** Continuación del módulo en Cisco Networking Academy con práctica activa en entorno local.
* **Proyecto 02 (*Dirty Cafe Sales* — SQLite / DBeaver):**
  * Configuración de carpeta `proyectos/02_dirty_cafe_sales/` e importación del dataset crudo (`10,000` registros) preservando todas las columnas como texto (`VARCHAR`/`NVARCHAR`) para evitar la pérdida de valores anómalos (`ERROR`, `UNKNOWN`).
  * Ejecución y documentación completa del script `01_dirty_cafe_auditoria.sql`: validación de unicidad de `Transaction ID`, auditoría de anomalías en variables categóricas y numéricas, verificación de consistencia aritmética ($0$ discrepancias en registros completos), clasificación de filas rescatables matemáticamente y extracción de la tabla maestra de precios únicos vs. compartidos.
* **Próximo paso:** Construir el pipeline de transformación e imputación en `02_dirty_cafe_limpieza.sql`.
---
### Día 02 — Viernes, 4 de diciembre de 2026
* **Python:** Avancé en *Fundamentos de Python 1* practicando variables, tipos de datos y operaciones básicas.
* **SQL & Negocio:** Construí la consulta `02_logicarga_impacto_financiero.sql` usando CTEs para cuantificar el flete total y el flete en riesgo (USD) sobre los 20 envíos válidos de *LogiCarga B2B*.
* **Visualización:** Exporté los resultados limpios a Google Sheets y generé los gráficos comparativos de cumplimiento SLA y exposición financiera por transportista.
* **Portafolio:** Documenté el caso completo de *LogiCarga B2B* en `README.md` dejando listo el Proyecto 01 en GitHub.
---

### Día 01 — Jueves, 3 de diciembre de 2026
* **Foco del día:** Fundamentos de Python 1 + Auditoría SQL de cumplimiento SLA (*LogiCarga B2B*).
* **Lo que construí:** Script SQL en DBeaver/SQLite (`01_logicarga_auditoria_sla.sql`) con limpieza de cadenas (`TRIM`, `REPLACE`, `UPPER`), neutralización de nulos y anomalías (`CASE WHEN` + `CAST`) y agregación modular con CTE (`WITH` + `GROUP BY`).
* **Hallazgo clave de negocio:** Se replicó en SQL el contraste de cumplimiento SLA entre transportistas (**ANDESEXPRESS: 88.89 %** vs. **CARGOSUR: 0.00 %**), aislando 4 guías no entregadas (incluyendo un código de error `999` en la guía `G-515`) para evitar sesgos en los tiempos promedio reales.
* **Bloqueo superado:** Diferencias de sintaxis entre BigQuery (`SAFE_CAST`, `FLOAT64`) y SQLite (`CAST`, `REAL`) + verificación de esquema de columnas con `PRAGMA table_info`.