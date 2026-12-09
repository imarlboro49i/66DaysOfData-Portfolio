# Proyecto 02: Auditoría, Limpieza e Inteligencia de Negocio — Dirty Cafe Sales

## 1. Contexto y Objetivo del Proyecto
El dataset **Dirty Cafe Sales** contiene **10,000 registros transaccionales** de una cafetería durante el año 2023 con alta degradación en la calidad de captura: valores textuales corruptos (`ERROR`, `UNKNOWN`), celdas vacías, tipos de datos mixtos y precios o cantidades faltantes.

El objetivo de este proyecto fue diseñar un flujo completo de **ingeniería y análisis de datos en SQL (SQLite / DBeaver)** capaz de auditar la integridad del archivo crudo, recuperar información faltante mediante reglas determinísticas sin sesgar la muestra y extraer indicadores clave de rendimiento (KPIs) para la toma de decisiones comerciales y operativas.

---

## 2. Arquitectura del Pipeline SQL

El flujo de trabajo está dividido en tres scripts reproducibles:

1. **[`01_dirty_cafe_auditoria.sql`](./01_dirty_cafe_auditoria.sql):**
   * Ingesta de las 10,000 filas como `TEXT` para preservar anomalías sin pérdida silenciosa.
   * Validación de unicidad de `Transaction ID`, perfilado de valores inválidos por columna y comprobación de consistencia aritmética ($0$ discrepancias en registros completos).
   * Extracción de la tabla maestra de precios del menú para identificar productos con **precio único** (imputables) frente a productos con **precio compartido** (no imputables sin ambigüedad).

2. **[`02_dirty_cafe_limpieza.sql`](./02_dirty_cafe_limpieza.sql):**
   * Pipeline estructurado con **CTEs encadenados** que materializa la tabla limpia `clean_cafe_sales` sin alterar la fuente original (`dirty_cafe_sales`).
   * **Estandarización:** Limpieza de espacios y caracteres ocultos (`CHAR(13)`), convirtiendo `'ERROR'`, `'UNKNOWN'` y cadenas vacías en `NULL` o `'Unknown'` según la naturaleza analítica de cada campo.
   * **Imputación bidireccional del menú:** Asignación de `Price Per Unit` a partir de `Item` y rescate de `Item` únicamente cuando el precio recuperado es unívoco (`Cookie = $1.0`, `Tea = $1.5`, `Coffee = $2.0`, `Salad = $5.0`). Los precios compartidos (`$3.0` para *Cake/Juice* y `$4.0` para *Sandwich/Smoothie*) se preservaron como `'Unknown'` para evitar sesgos.
   * **Rescate aritmético:** Reconstrucción de `Quantity` y `Total Spent` mediante la identidad $\text{Total Spent} = \text{Quantity} \times \text{Price Per Unit}$.

3. **[`03_dirty_cafe_analisis.sql`](./03_dirty_cafe_analisis.sql):**
   * Consultas de negocio sobre `clean_cafe_sales` utilizando agregaciones condicionales, funciones de fecha (`STRFTIME`) y funciones de ventana (`RANK() OVER PARTITION BY`).

---

## 3. Resultados de Calidad de Datos (Antes vs. Después)

| Variable | Registros Válidos Post-Limpieza | Tasa de Recuperación / Cobertura | Tratamiento Aplicado |
| :--- | :---: | :---: | :--- |
| **Transaction ID** | 10,000 / 10,000 | **100.00 %** | Llave primaria única validada sin duplicados. |
| **Price Per Unit** | 9,994 / 10,000 | **99.94 %** | Imputado vía tabla maestra de menú y cociente $\text{Total} / \text{Qty}$. |
| **Quantity & Total Spent** | 9,977 / 10,000 | **99.77 %** | Reconstruido matemáticamente; 23 filas con 2+ variables nulas mantenidas en `NULL`. |
| **Transaction Date** | 9,540 / 10,000 | **95.40 %** | 460 fechas corruptas convertidas a `NULL` y filtradas solo en series temporales. |
| **Item (Producto)** | 9,520 / 10,000 | **95.20 %** | 480 registros etiquetados como `Unknown` por ambigüedad de precio compartido. |
| **Consistencia Aritmética** | 9,977 / 9,977 | **100.00 %** | **0 errores aritméticos** verificados tras la transformación. |

---

## 4. Hallazgos Clave de Negocio

* **KPIs Globales (Base: 9,977 transacciones válidas):** Se registraron **30,170 unidades vendidas** y **$89,096.00** en ingresos totales, con un **ticket promedio de $8.93** y **3.02 unidades** por orden.
* **Paradoja Volumen vs. Facturación:** **Coffee** lidera en volumen físico (**3,904 unidades** en 1,286 órdenes), pero ocupa el 6.º lugar en ingresos (**$7,808.00**, **8.76 %**) por su bajo precio unitario ($2.00). En contraste, **Salad** ($5.00) genera el **21.43 %** de la facturación total (**$19,095.00**) con un ticket promedio de **$15.04**, y junto con **Sandwich** (**15.39 %**) y **Smoothie** (**14.98 %**) aporta más de la mitad (**51.80 %**) de los ingresos del negocio.
* **Comportamiento por Canal (`In-store` vs. `Takeaway`):** Ambos canales presentan un volumen de demanda equilibrado (~30.2 % cada uno), con **Salad**, **Sandwich** y **Smoothie** liderando el Top 3 en ambos entornos. Sin embargo, **Juice** supera a **Cake** en consumo dentro del local ($3,309.00 vs. $2,973.00), mientras que **Cake** supera a **Juice** en pedidos para llevar ($3,144.00 vs. $2,976.00).
* **Estacionalidad Anual y Semanal:** La facturación mensual en 2023 es altamente estable (entre **$6,644.00** en febrero y **$7,353.00** en junio), con pico de transacciones en **octubre** (837 órdenes). Por día de la semana, **jueves** registra la mayor facturación (**$12,401.50**) y **viernes** el mayor flujo de órdenes (**1,383**).

---

## 5. Recomendaciones Accionables

1. **Corregir validaciones obligatorias en el sistema POS:** El **39.62 %** de las ventas carecen de canal (`Location`) y el **31.76 %** no registran método de pago (`Payment Method`). Configurar estos campos como selección obligatoria en caja eliminará la ceguera operativa sin fricción para el cajero.
2. **Estrategia de venta cruzada (*Cross-Selling*):** Aprovechar el alto tráfico de clientes que compran **Coffee** (líder en unidades) y **Cookie** en modalidad *Takeaway* mediante combos de desayuno con **Sandwich** o **Cake** para elevar el ticket promedio de esos pedidos ($6.07 y $2.97 respectivamente).
3. **Proteger disponibilidad e inventario de productos de alto margen:** Priorizar el abastecimiento de insumos frescos para **Salad**, **Sandwich** y **Smoothie** especialmente entre **jueves y domingo**, cuando se concentra el mayor flujo de facturación semanal.