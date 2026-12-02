# Préstamos SBA de bienes raíces comerciales (California): análisis de riesgo de default

📌 Read in English: [README.md](README.md)

Análisis con SQL + Python + Power BI de 2.099 préstamos comerciales de bienes raíces en California garantizados por la SBA (aprobados entre 1989 y 2011). El objetivo es ver dónde se concentran los defaults y las pérdidas, y qué factores siguen importando cuando se controlan los demás.

## Resumen ejecutivo

- **Total:** 686 de 2.099 préstamos cayeron en default (32,7%), con USD 42,1 M en pérdidas por castigo.
- **El año de aprobación es lo que más pesa.** Los 1.111 préstamos aprobados en 2005–2008 (justo antes de la crisis inmobiliaria) fallan 50,0%, contra 13,2% del resto. Concentran el **84% de las pérdidas** (USD 35,5 M de 42,1 M).
- **El plazo es el factor más fuerte del préstamo en esta muestra.** Los de menos de 5 años fallan 86,1%; los de 20 años o más, 4,5%. El patrón se repite en los dos períodos, pero parte puede venir de cómo se armó el dataset (ver Limitaciones: sesgo de selección).
- **La garantía y el tamaño de la empresa parecen riesgosos en una tabla simple, pero no cuando se controla el plazo.** En una regresión logística con período de aprobación, plazo, garantía, tamaño y monto, solo el período y el plazo siguen siendo significativos.

## Hallazgos principales

### 1. Cuándo se concentra el riesgo (año de aprobación)

| Período de aprobación | Préstamos | Defaults | Tasa de default | Pérdidas |
|---|---|---|---|---|
| 2005–2008 | 1.111 | 556 | 50,0% | ≈ USD 35,5 M |
| Resto de los años | 988 | 130 | 13,2% | ≈ USD 6,6 M |

El pico es 2007: 404 préstamos, 60,9% de default, ≈ USD 15,6 M en pérdidas.

### 2. Tasa de default por plazo

El plazo está guardado en meses (60 = 5 años).

| Plazo | Préstamos | Defaults | Tasa de default | Pérdidas |
|---|---|---|---|---|
| Menos de 5 años | 495 | 426 | 86,1% | ≈ USD 16,3 M |
| 5 a 9 años | 834 | 223 | 26,7% | ≈ USD 15,3 M |
| 10 a 19 años | 193 | 11 | 5,7% | ≈ USD 2,9 M |
| 20 años o más | 577 | 26 | 4,5% | ≈ USD 7,7 M |

La misma comparación dentro de cada período (defaults entre paréntesis):

| Plazo | 2005–2008 | Resto |
|---|---|---|
| Menos de 5 años | 91,0% de 368 (335) | 71,7% de 127 (91) |
| 5 a 9 años | 37,5% de 501 (188) | 10,5% de 333 (35) |
| 10 a 19 años | 17,5% de 40 (7) | 2,6% de 153 (4) |
| 20 años o más | 12,9% de 202 (26) | 0,0% de 375 (0) |

Los plazos cortos fallan mucho más en los dos períodos, y los préstamos de 2005–2008 fallan más en todos los plazos. Las filas con menos de 10 defaults no hay que sobreinterpretarlas.

### 3. Garantía y tamaño de la empresa: tablas simples

| Garantía de la SBA | Préstamos | Tasa de default |
|---|---|---|
| Menos de 50% | 3 | 0,0% (muy pocos) |
| 50–79% | 1.506 | 39,1% |
| 80% o más | 590 | 16,4% |

| Empleados (NoEmp) | Préstamos | Tasa de default |
|---|---|---|
| Micro (0–5) | 1.364 | 38,3% |
| Chica (6–20) | 570 | 25,6% |
| Más de 20 | 165 | 10,3% |

Estas diferencias existen en los datos crudos, pero mezclan otros factores (ver la sección siguiente).

### 4. Qué sobrevive al controlar todo (regresión logística)

Odds ratios de `notebooks/credit_risk_model.py` (mayor que 1 = más riesgo, menor que 1 = menos riesgo):

| Factor | Modelo 1 (3 factores) | Modelo 2 (+ plazo, monto) | Intervalo 95%, modelo 2 |
|---|---|---|---|
| Aprobado en 2005–2008 | 5,8 | **5,0** | 3,9 – 6,5 |
| Plazo, por cada mes extra | n/a | **0,977** | 0,974 – 0,980 |
| Empresa micro (0–5 empleados) | 1,8 | 1,06 (p = 0,69) | 0,80 – 1,40 |
| Garantía 50–79% | 2,5 | 0,82 (p = 0,24) | 0,60 – 1,14 |
| Monto del préstamo (log) | n/a | 1,09 (p = 0,15) | 0,97 – 1,23 |

- El período de aprobación y el plazo mantienen un efecto fuerte. Cada año extra de plazo baja las chances de default cerca de un cuarto.
- El efecto de micro y de garantía que se veía en las tablas simples desaparece al incluir el plazo. Lo más probable es que estén ligados al tipo de préstamo: las micro y las garantías intermedias se concentran en los préstamos cortos. Esto **no** prueba que nunca importen, solo que no aportan nada una vez conocido el plazo.
- El pseudo R² pasa de 0,16 a 0,32: el modelo explica buena parte del default, pero no todo.

## Recomendaciones (hipótesis a probar, no impacto medido)

- **Período de aprobación:** un prestamista tendría que vigilar cuánto origina en épocas de auge, porque los préstamos de 2005–2008 fallaron mucho más.
- **Plazos cortos:** revisar con más cuidado los préstamos de menos de 5 años, que tienen la tasa más alta en los dos períodos.
- **Garantía y tamaño:** no usarlos como señales de riesgo por sí solas. Hay que volver a probarlos con más variables (tipo de préstamo, colateral) antes de actuar.

Los datos son descriptivos: muestran qué acompaña al default, no qué lo causa.

## Limitaciones

- **Muestra chica y de un solo segmento:** 2.099 préstamos de bienes raíces en California, no toda la cartera de la SBA. Las tasas (por ejemplo 86% en préstamos cortos) no se deben generalizar.
- **Período:** préstamos aprobados entre 1989 y 2011.
- **Sin causalidad:** los resultados son correlaciones. La tasa de interés, las finanzas del deudor, el colateral y el tipo de préstamo no están en los datos.
- **Sin datos de flujo de caja:** no hay ingresos ni servicio de deuda del deudor, así que no se puede calcular el DSCR.
- **Un solo sector:** todos los préstamos son NAICS 53 (Bienes Raíces), no hay comparación entre sectores.
- **Calidad de datos:** 3 préstamos tienen Term = 0 (todos en default). `SBA_Guarantee_Pct` tiene decimales por redondeo (79,9987 es en realidad 80%), por eso los tramos usan `>=` y `<`.
- **Totales de pérdidas:** 11 préstamos marcados como pagados (`P I F`) igual tienen un monto de castigo (USD 0,1 M, el 0,25% del total). Se mantienen en las cifras de pérdidas; las conclusiones no cambian sin ellos.
- **El tramo de 20 años o más es una regla, no una observación:** el dataset marca como respaldados por inmuebles (`RealEstate = 1`) a los préstamos de 240 meses o más, así que esa marca es simplemente el plazo. Que esos préstamos hayan tenido de verdad un inmueble como garantía es un supuesto.
- **Supuestos del modelo:** la regresión supone un efecto constante por cada mes de plazo y los mismos efectos en todos los períodos. Las tablas muestran que el período cambia el tamaño del efecto del plazo, así que los odds ratios son promedios.
- **Sesgo de selección (importante para el plazo):** el dataset solo incluye préstamos que terminaron castigados (`CHGOFF`) o pagados por completo (`P I F`); los que siguen vigentes no están. Los préstamos largos que se pagaron en su mayoría lo hicieron antes de tiempo (cerca del 98% habría vencido después de 2014), y los largos aprobados antes de 2005 tienen 0 defaults en 353 casos. Entonces la baja tasa de default de los plazos largos es en parte real y en parte resultado de quién entró a la muestra. El efecto del plazo se lee como una asociación en esta muestra, no como un efecto confirmado.
- **Grupos chicos:** algunas celdas tienen muy pocos defaults (por ejemplo 0 de 375 en los de 20 años o más fuera de 2005–2008). Cero defaults observados no significa riesgo cero.

## Stack y metodología

- **Python (Pandas):** limpieza en `notebooks/SBA.PY` (nulos, textos de moneda), variable objetivo `IsDefault` desde `MIS_Status`, campos derivados como `SBA_Guarantee_Pct` (`SBA_Appv / GrAppv`).
- **Python (statsmodels):** regresión logística en `notebooks/credit_risk_model.py`.
- **SQL (SQLite):** 8 consultas en `sql/risk_queries.sql`: chequeo de sector, garantía, tamaño, plazo, año de aprobación y tres cruces que controlan por período.
- **Power BI:** dashboard en `power_bi/`.

## Datos

Fuente: dataset "SBA Case" del artículo ["Should This Loan be Approved or Denied?"](https://doi.org/10.1080/10691898.2018.1434342) (Li, Mickel y Taylor, Journal of Statistics Education, 2018). 2.102 préstamos, 3 eliminados por falta de estado o de fecha de desembolso, quedan 2.099.

## Estructura del repositorio

```text
sba-commercial-credit-risk/
├── data/        # Datos originales y limpios
├── docs/        # Presentación (PDF)
├── notebooks/   # SBA.PY (limpieza) y credit_risk_model.py (regresión)
├── power_bi/    # Dashboard de Power BI (.pbix)
├── sql/         # Consultas analíticas (risk_queries.sql)
├── README.md / README_ES.md
└── requirements.txt
```

Presentación: [docs/SBA_Commercial_Credit_Risk_Presentation.pdf](docs/SBA_Commercial_Credit_Risk_Presentation.pdf)

## Cómo reproducirlo

1. Ejecutar `notebooks/SBA.PY` sobre `data/SBAcase.11.13.17.csv` para generar `SBA_Loans_Cleaned.csv`.
2. Importar `data/SBA_Loans_Cleaned.csv` en SQLite como tabla `sba_loans_cleaned`.
3. Correr las consultas de `sql/risk_queries.sql`.
4. Instalar las librerías (`pip install -r requirements.txt`) y ejecutar `python notebooks/credit_risk_model.py`.

👤 Autor: Agustín F. Sánchez · [LinkedIn](https://www.linkedin.com/in/agustin-f-sanchez-20a9202a2/)
