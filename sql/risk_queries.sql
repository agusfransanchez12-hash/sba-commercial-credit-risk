-- ==============================================================================
-- SBA Commercial Credit Risk & Loss Analysis
-- Author: Agustin Sanchez | Data & Risk Analyst
-- Target Dataset: sba_loans_cleaned.csv
-- Description: Core analytical SQL queries executed directly on the cleaned dataset.
-- ==============================================================================


-- ==============================================================================
-- 1. RISK ANALYSIS BY INDUSTRY SECTOR
-- Purpose: Ranks sectors by default rate, total monetary losses, and average disbursement.
-- NOTE: every loan in this dataset belongs to NAICS 53 (Real Estate), so this query
-- returns a single row. It is kept as a data check, not as a sector comparison.
-- ==============================================================================

SELECT 
    Sector,
    COUNT(*) AS Total_Prestamos,
    SUM(IsDefault) AS Cantidad_Defaults,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct,
    ROUND(SUM(ChgOffPrinGr), 2) AS Perdida_Total_USD,
    ROUND(AVG(DisbursementGross), 2) AS Promedio_Monto_Prestado
FROM sba_loans_cleaned
GROUP BY Sector
ORDER BY Default_Rate_Pct DESC;


-- ==============================================================================
-- 2. CREDIT RISK BY SBA STATE GUARANTEE COVERAGE BANDS
-- Purpose: Segments loans into High (>=80%), Medium (50-79%), and Low (<50%) guarantee.
-- NOTE: always read Total_Prestamos next to Perdida_Total_USD. The Low band holds
-- only 3 loans, so the losses concentrate in the Medium band.
-- ==============================================================================

SELECT 
    CASE 
        WHEN SBA_Guarantee_Pct >= 80 THEN 'Garantía Alta (>= 80%)'
        WHEN SBA_Guarantee_Pct >= 50 THEN 'Garantía Media (50% - 79%)'
        ELSE 'Garantía Baja (< 50%)'
    END AS Rango_Garantia,
    COUNT(*) AS Total_Prestamos,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct,
    ROUND(SUM(ChgOffPrinGr), 2) AS Perdida_Total_USD,
    ROUND(AVG(GrAppv), 2) AS Promedio_Monto_Aprobado
FROM sba_loans_cleaned
GROUP BY 1
ORDER BY Default_Rate_Pct DESC;


-- ==============================================================================
-- 3. VULNERABILITY SEGMENTATION BY BUSINESS SIZE (NUMBER OF EMPLOYEES)
-- Purpose: Groups borrowers by the company's own headcount (NoEmp).
-- Definition used in the whole project: MICRO = 0 to 5 employees.
-- Note: Total_Jobs_Impacted (jobs created + retained by the loan) is NOT a size measure.
-- ==============================================================================

SELECT 
    CASE 
        WHEN NoEmp <= 5 THEN 'Micro (0 - 5 Empleados)'
        WHEN NoEmp <= 20 THEN 'Chica (6 - 20 Empleados)'
        ELSE 'Mediana+ (Más de 20 Empleados)'
    END AS Segmento_Empleos,
    COUNT(*) AS Total_Prestamos,
    SUM(IsDefault) AS Defaults,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct
FROM sba_loans_cleaned
GROUP BY 1
ORDER BY Default_Rate_Pct DESC;


-- ==============================================================================
-- 4. LOAN TERM VULNERABILITY ANALYSIS (MATURITY RISK)
-- Purpose: Groups loans by maturity duration (<5, 5-9, 10-19, 20+ years).
-- NOTE: Term is expressed in MONTHS (60 = 5 years, 240 = 20 years).
-- NOTE: 3 loans have Term = 0 (data quality issue); they fall in the shortest band.
-- ==============================================================================

SELECT 
    CASE 
        WHEN Term < 60 THEN '1) Corto (< 5 años)'
        WHEN Term < 120 THEN '2) 5 a 9 años'
        WHEN Term < 240 THEN '3) 10 a 19 años'
        ELSE '4) Largo (>= 20 años)'
    END AS Categoria_Plazo,
    COUNT(*) AS Total_Prestamos,
    SUM(IsDefault) AS Defaults,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct,
    ROUND(SUM(ChgOffPrinGr), 2) AS Perdida_Acumulada_USD
FROM sba_loans_cleaned
GROUP BY 1
ORDER BY 1;


-- ==============================================================================
-- 5. COHORT (VINTAGE) ANALYSIS: DEFAULTS BY APPROVAL YEAR
-- Purpose: Shows WHEN the risk concentrates. Loans approved in 2005-2008 (just
-- before the 2008 housing crisis) hold most of the defaults and losses.
-- ==============================================================================

SELECT 
    ApprovalFY,
    COUNT(*) AS Total_Prestamos,
    SUM(IsDefault) AS Defaults,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct,
    ROUND(SUM(ChgOffPrinGr), 0) AS Perdida_Total_USD
FROM sba_loans_cleaned
GROUP BY ApprovalFY
ORDER BY ApprovalFY;


-- ==============================================================================
-- 6. CONTROLLING FOR THE COHORT: GUARANTEE BAND x APPROVAL PERIOD
-- Purpose: Checks whether the guarantee effect survives when comparing loans of the
-- same period. Always read Defaults next to the rate: small groups mislead.
-- ==============================================================================

SELECT 
    CASE WHEN ApprovalFY BETWEEN 2005 AND 2008 THEN 'Cohorte 2005-2008' ELSE 'Resto' END AS Cohorte,
    CASE 
        WHEN SBA_Guarantee_Pct >= 80 THEN 'Alta (>=80%)'
        WHEN SBA_Guarantee_Pct >= 50 THEN 'Media (50-79%)'
        ELSE 'Baja (<50%)'
    END AS Rango_Garantia,
    COUNT(*) AS Total_Prestamos,
    SUM(IsDefault) AS Defaults,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct
FROM sba_loans_cleaned
GROUP BY 1, 2
ORDER BY 1, 2;


-- ==============================================================================
-- 7. CONTROLLING FOR THE COHORT: COMPANY SIZE x APPROVAL PERIOD
-- ==============================================================================

SELECT 
    CASE WHEN ApprovalFY BETWEEN 2005 AND 2008 THEN 'Cohorte 2005-2008' ELSE 'Resto' END AS Cohorte,
    CASE 
        WHEN NoEmp <= 5 THEN 'Micro (0-5)'
        WHEN NoEmp <= 20 THEN 'Chica (6-20)'
        ELSE 'Mediana+ (>20)'
    END AS Tamano,
    COUNT(*) AS Total_Prestamos,
    SUM(IsDefault) AS Defaults,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct
FROM sba_loans_cleaned
GROUP BY 1, 2
ORDER BY 1, 2;


-- ==============================================================================
-- 8. CONTROLLING FOR THE COHORT: LOAN TERM x APPROVAL PERIOD
-- Purpose: Term is the strongest predictor besides the approval year (see
-- notebooks/credit_risk_model.py). Note the groups with very few defaults.
-- ==============================================================================

SELECT 
    CASE WHEN ApprovalFY BETWEEN 2005 AND 2008 THEN 'Cohorte 2005-2008' ELSE 'Resto' END AS Cohorte,
    CASE 
        WHEN Term < 60 THEN '1) Corto (< 5 años)'
        WHEN Term < 120 THEN '2) 5 a 9 años'
        WHEN Term < 240 THEN '3) 10 a 19 años'
        ELSE '4) Largo (>= 20 años)'
    END AS Plazo,
    COUNT(*) AS Total_Prestamos,
    SUM(IsDefault) AS Defaults,
    ROUND(AVG(IsDefault) * 100, 2) AS Default_Rate_Pct
FROM sba_loans_cleaned
GROUP BY 1, 2
ORDER BY 1, 2;
