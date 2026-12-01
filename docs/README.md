SBA Commercial Real Estate Loans (California): Default Risk Analysis

📌 Leer en español: README_ES.md

SQL + Python + Power BI analysis of 2,099 SBA-guaranteed commercial real estate loans in California (approved 1989–2011) to find where defaults and charge-off losses concentrate.

Executive Summary
Overall: 686 of 2,099 loans defaulted (32.7%), with USD 42.1M in charge-off losses.
Guarantee coverage matters: loans with a 50–79% SBA guarantee default 39.1% of the time and hold ≈91% of all losses (≈USD 38.5M). Loans with 80%+ coverage default 16.4%, about 2.4x less often.
Short terms are the riskiest: loans under 5 years default 86.1%, against 22.3% for 5–15 years and 5.9% for 15+ years.
Small companies default more: firms with 1–5 employees default 38.0%, against 10.3% for firms with more than 20.
Key Findings
1. Default rate and losses by SBA guarantee coverage
Guarantee coverage	Loans	Default rate	Charge-off losses
Under 50%	3	0.0%	USD 0
50–79%	1,506	39.1%	≈ USD 38.5M
80% or more	590	16.4%	≈ USD 3.6M

The under-50% band has only 3 loans, so it cannot support any conclusion. The losses sit in the 50–79% band.

2. Default rate by loan term
Term	Loans	Default rate	Charge-off losses
Under 5 years	495	86.1%	≈ USD 16.3M
5–15 years	1,010	22.3%	≈ USD 15.7M
Over 15 years	594	5.9%	≈ USD 10.1M

Term is stored in months (60 = 5 years).

3. Default rate by company size (employees)
Employees (NoEmp)	Loans	Default rate
0	10	80.0% (too few loans to rely on)
1–5	1,354	38.0%
6–20	570	25.6%
More than 20	165	10.3%
Recommendations (hypotheses to test, not measured impact)
Guarantee coverage: test requiring 80%+ coverage for new loans. Loans in that band default far less in this data.
Short maturities: review loans under 5 years more closely, or add grace periods, since their default rate is the highest.
Small borrowers: apply stricter review or stress tests to companies with 1–5 employees.

The data is descriptive: it shows where defaults concentrate, not why, so these are ideas to validate and not forecasts.

Limitations
Small, single-segment sample: 2,099 California real estate loans, not the full SBA portfolio.
Period: loans approved between 1989 and 2011.
No causality: the results are correlations. Loan size, interest rate, borrower finances and the economic cycle are not controlled for.
No cash-flow data: the dataset has no borrower income or debt service, so ratios such as DSCR cannot be calculated from it.
Single sector: every loan belongs to NAICS 53 (Real Estate), so there is no sector comparison.
Tech Stack & Methodology
Python (Pandas): cleaning (nulls, currency strings), target variable IsDefault from MIS_Status, and derived fields such as SBA_Guarantee_Pct (SBA_Appv / GrAppv).
SQL (SQLite): segmentation queries by guarantee band, term, company size and sector.
Power BI: dashboard in power_bi/.
Data

Source: the "SBA Case" dataset from "Should This Loan be Approved or Denied?" (Li, Mickel & Taylor, Journal of Statistics Education, 2018). 2,102 loans, 3 removed for missing status or disbursement date, leaving 2,099.

Repository Structure
text
sba-commercial-credit-risk/
├── data/        # Raw and cleaned datasets
├── docs/        # README (EN / ES)
├── notebooks/   # Python cleaning script (SBA.PY)
├── power_bi/    # Power BI dashboard (.pbix)
└── sql/         # Analytical queries (risk_queries.sql)
How to Reproduce
Run notebooks/SBA.PY on data/SBAcase.11.13.17.csv to generate SBA_Loans_Cleaned.csv.
Import data/SBA_Loans_Cleaned.csv into SQLite as a table named sba_loans_cleaned.
Run the queries in sql/risk_queries.sql.

👤 Author: Agustín F. Sánchez · [LinkedIn](https://www.linkedin.com/in/agustin-f-sanchez-20a9202a2/)