Préstamos SBA de Bienes Raíces Comerciales (California): Análisis de Riesgo de Default

📌 Read this in English: README.md

Análisis con SQL + Python + Power BI de 2.099 préstamos comerciales inmobiliarios de California garantizados por la SBA (aprobados entre 1989 y 2011), para encontrar dónde se concentran los defaults y las pérdidas por castigo.

Resumen Ejecutivo
En general: 686 de 2.099 préstamos entraron en default (32,7 %), con USD 42,1 M en pérdidas por castigo.
La cobertura de la garantía importa: los préstamos con garantía de 50 a 79 % caen en default el 39,1 % de las veces y concentran ≈91 % de las pérdidas (≈USD 38,5 M). Los de 80 % o más caen el 16,4 %, unas 2,4 veces menos.
Los plazos cortos son los más riesgosos: los préstamos de menos de 5 años caen en default el 86,1 %, contra 22,3 % entre 5 y 15 años y 5,9 % a más de 15 años.
Las empresas chicas fallan más: las de 1 a 5 empleados caen el 38,0 %, contra 10,3 % las de más de 20.
Hallazgos Principales
1. Default y pérdidas según la cobertura de la garantía SBA
Cobertura de garantía	Préstamos	Tasa de default	Pérdidas por castigo
Menos de 50 %	3	0,0 %	USD 0
50 a 79 %	1.506	39,1 %	≈ USD 38,5 M
80 % o más	590	16,4 %	≈ USD 3,6 M

La franja de menos de 50 % tiene solo 3 préstamos, así que no permite sacar conclusiones. Las pérdidas están en la franja de 50 a 79 %.

2. Default según el plazo del préstamo
Plazo	Préstamos	Tasa de default	Pérdidas por castigo
Menos de 5 años	495	86,1 %	≈ USD 16,3 M
5 a 15 años	1.010	22,3 %	≈ USD 15,7 M
Más de 15 años	594	5,9 %	≈ USD 10,1 M

Term está en meses (60 = 5 años).

3. Default según el tamaño de la empresa (empleados)
Empleados (NoEmp)	Préstamos	Tasa de default
0	10	80,0 % (muy pocos préstamos para confiar)
1 a 5	1.354	38,0 %
6 a 20	570	25,6 %
Más de 20	165	10,3 %
Recomendaciones (hipótesis a probar, no impacto medido)
Cobertura de garantía: probar exigir 80 % o más en los préstamos nuevos. En estos datos, los de esa franja caen mucho menos en default.
Plazos cortos: revisar con más cuidado los préstamos de menos de 5 años, o sumarles períodos de gracia, porque tienen la tasa más alta.
Prestatarios chicos: aplicar una revisión más estricta o pruebas de estrés a las empresas de 1 a 5 empleados.

Los datos son descriptivos: muestran dónde se concentran los defaults, no por qué. Por eso son ideas para validar y no pronósticos.

Limitaciones
Muestra chica y de un solo segmento: 2.099 préstamos inmobiliarios de California, no toda la cartera de la SBA.
Período: préstamos aprobados entre 1989 y 2011.
Sin causalidad: los resultados son correlaciones. No se controla por monto del préstamo, tasa de interés, finanzas del prestatario ni ciclo económico.
Sin datos de flujo de caja: el dataset no tiene ingresos ni servicio de deuda del prestatario, así que no se puede calcular el DSCR.
Un solo sector: todos los préstamos son de NAICS 53 (Bienes Raíces), por lo que no hay comparación entre sectores.
Stack y Metodología
Python (Pandas): limpieza (nulos, textos con moneda), variable objetivo IsDefault a partir de MIS_Status, y campos derivados como SBA_Guarantee_Pct (SBA_Appv / GrAppv).
SQL (SQLite): consultas de segmentación por franja de garantía, plazo, tamaño de empresa y sector.
Power BI: dashboard en power_bi/.
Datos

Fuente: el dataset "SBA Case" del artículo "Should This Loan be Approved or Denied?" (Li, Mickel y Taylor, Journal of Statistics Education, 2018). 2.102 préstamos, de los cuales se descartaron 3 por falta de estado o de fecha de desembolso, quedando 2.099.

Estructura del Repositorio
text
sba-commercial-credit-risk/
├── data/        # Datasets originales y limpios
├── docs/        # README (EN / ES)
├── notebooks/   # Script de limpieza en Python (SBA.PY)
├── power_bi/    # Dashboard de Power BI (.pbix)
└── sql/         # Consultas analíticas (risk_queries.sql)
Cómo Reproducirlo
Corré notebooks/SBA.PY sobre data/SBAcase.11.13.17.csv para generar SBA_Loans_Cleaned.csv.
Importá data/SBA_Loans_Cleaned.csv a SQLite como una tabla llamada sba_loans_cleaned.
Corré las consultas de sql/risk_queries.sql.

👤 Autor: Agustín F. Sánchez · (https://www.linkedin.com/in/agustin-f-sanchez-20a9202a2/)