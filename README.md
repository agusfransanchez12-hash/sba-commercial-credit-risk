# SBA Commercial Real Estate Loans (California): Default Risk Analysis

📌 Leer en español: [README_ES.md](README_ES.md)

SQL + Python + Power BI analysis of 2,099 SBA-guaranteed commercial real estate loans in California (approved 1989–2011) to find where defaults and charge-off losses concentrate, and which factors still matter once the others are controlled.

## Executive Summary

- **Overall:** 686 of 2,099 loans defaulted (32.7%), with USD 42.1M in charge-off losses.
- **When the loan was approved matters most.** The 1,111 loans approved in 2005–2008 (just before the housing crisis) default 50.0%, against 13.2% for the rest. They hold **84% of all losses** (USD 35.5M of 42.1M).
- **Loan term is the strongest loan-level factor in this sample.** Loans under 5 years default 86.1%; loans of 20+ years default 4.5%. The pattern holds in both periods, but part of it may come from how the dataset was built (see Limitations: selection bias).
- **Guarantee coverage and company size look risky in a simple table, but not once term is controlled.** In a logistic regression with approval period, term, guarantee, size and loan amount, only approval period and term stay statistically significant.

## Key Findings

### 1. When the risk concentrates (approval year)

| Approval period | Loans | Defaults | Default rate | Charge-off losses |
|---|---|---|---|---|
| 2005–2008 | 1,111 | 556 | 50.0% | ≈ USD 35.5M |
| All other years | 988 | 130 | 13.2% | ≈ USD 6.6M |

The peak is 2007: 404 loans, 60.9% default, ≈ USD 15.6M in losses.

### 2. Default rate by loan term

Term is stored in months (60 = 5 years).

| Term | Loans | Defaults | Default rate | Charge-off losses |
|---|---|---|---|---|
| Under 5 years | 495 | 426 | 86.1% | ≈ USD 16.3M |
| 5 to 9 years | 834 | 223 | 26.7% | ≈ USD 15.3M |
| 10 to 19 years | 193 | 11 | 5.7% | ≈ USD 2.9M |
| 20 years or more | 577 | 26 | 4.5% | ≈ USD 7.7M |

The same comparison inside each approval period (defaults in brackets):

| Term | 2005–2008 | Other years |
|---|---|---|
| Under 5 years | 91.0% of 368 (335) | 71.7% of 127 (91) |
| 5 to 9 years | 37.5% of 501 (188) | 10.5% of 333 (35) |
| 10 to 19 years | 17.5% of 40 (7) | 2.6% of 153 (4) |
| 20 years or more | 12.9% of 202 (26) | 0.0% of 375 (0) |

Short terms fail much more in both periods, and the 2005–2008 loans fail more at every term. Rows with fewer than 10 defaults should not be over-read.

### 3. Guarantee coverage and company size: simple tables

| Guarantee coverage | Loans | Default rate |
|---|---|---|
| Under 50% | 3 | 0.0% (too few loans) |
| 50–79% | 1,506 | 39.1% |
| 80% or more | 590 | 16.4% |

| Employees (NoEmp) | Loans | Default rate |
|---|---|---|
| Micro (0–5) | 1,364 | 38.3% |
| Small (6–20) | 570 | 25.6% |
| More than 20 | 165 | 10.3% |

These simple gaps are real in the raw data, but they mix up other factors (see the next section).

### 4. What survives when everything is controlled (logistic regression)

Odds ratios from `notebooks/credit_risk_model.py` (above 1 = more risk, below 1 = less risk):

| Factor | Model 1 (3 factors) | Model 2 (+ term, amount) | 95% interval, model 2 |
|---|---|---|---|
| Approved 2005–2008 | 5.8 | **5.0** | 3.9 – 6.5 |
| Term, per extra month | n/a | **0.977** | 0.974 – 0.980 |
| Micro company (0–5 employees) | 1.8 | 1.06 (p = 0.69) | 0.80 – 1.40 |
| Guarantee 50–79% | 2.5 | 0.82 (p = 0.24) | 0.60 – 1.14 |
| Loan amount (log) | n/a | 1.09 (p = 0.15) | 0.97 – 1.23 |

- Approval period and term keep a strong effect. Each extra year of term lowers the odds of default by about a quarter.
- The micro and guarantee effects from the simple tables disappear once term is in the model. They are most likely tied to loan type: micro firms and mid-range guarantees concentrate in short loans. This does **not** prove they never matter, only that they add nothing once term is known.
- Pseudo R² goes from 0.16 to 0.32: the model explains a good part of the default but not all of it.

## Recommendations (hypotheses to test, not measured impact)

- **Approval period:** a lender should watch how many loans it originates in boom years, since 2005–2008 loans failed far more.
- **Short maturities:** review loans under 5 years more closely, since their default rate is the highest in both periods.
- **Guarantee and company size:** do not treat them as standalone risk signals. Test them again with more variables (loan type, collateral) before acting.

The data is descriptive: it shows what goes together with default, not what causes it.

## Limitations

- **Small, single-segment sample:** 2,099 California real estate loans, not the full SBA portfolio. Default rates here (for example 86% on short loans) should not be generalized.
- **Period:** loans approved between 1989 and 2011.
- **No causality:** the results are correlations. Interest rate, borrower finances, collateral and loan type are not in the data.
- **No cash-flow data:** no borrower income or debt service, so ratios such as DSCR cannot be calculated.
- **Single sector:** every loan belongs to NAICS 53 (Real Estate), so there is no sector comparison.
- **Data quality:** 3 loans have Term = 0 (all defaulted). `SBA_Guarantee_Pct` has rounding decimals (79.9987 is really 80%), so bands use `>=` and `<`.
- **Loss totals:** 11 loans marked paid in full (`P I F`) still carry a charge-off amount (USD 0.1M, 0.25% of the total). They are kept in the loss figures; the conclusions do not change without them.
- **The 20+ year band is a rule, not an observation:** the dataset flags loans of 240+ months as real-estate-backed (`RealEstate = 1`), so that flag is just term. Whether those loans really had property collateral is an assumption.
- **Model assumptions:** the regression assumes a constant effect per month of term and the same effects in every period. The tables show the approval period changes the size of the term effect, so the odds ratios are averages.
- **Selection bias (important for term):** the dataset only contains loans that ended as charged off (`CHGOFF`) or paid in full (`P I F`); loans still active are not included. Long-term loans that paid in full mostly did so early (about 98% of them would have matured after 2014), and long-term loans approved before 2005 show 0 defaults in 353 cases. So the low default rate of long terms is partly real and partly the result of who is in the sample. Read the term effect as an association in this sample, not as a confirmed effect.
- **Small groups:** some cells have very few defaults (for example 0 of 375 for 20+ year loans outside 2005–2008). Zero observed defaults does not mean zero risk.

## Tech Stack & Methodology

- **Python (Pandas):** cleaning in `notebooks/SBA.PY` (nulls, currency strings), target variable `IsDefault` from `MIS_Status`, derived fields such as `SBA_Guarantee_Pct` (`SBA_Appv / GrAppv`).
- **Python (statsmodels):** logistic regression in `notebooks/credit_risk_model.py`.
- **SQL (SQLite):** 8 queries in `sql/risk_queries.sql`: sector check, guarantee, size, term, approval year, and three cross-tabs that control for the approval period.
- **Power BI:** dashboard in `power_bi/`.

## Data

Source: the "SBA Case" dataset from ["Should This Loan be Approved or Denied?"](https://doi.org/10.1080/10691898.2018.1434342) (Li, Mickel & Taylor, Journal of Statistics Education, 2018). 2,102 loans, 3 removed for missing status or disbursement date, leaving 2,099.

## Repository Structure

```text
sba-commercial-credit-risk/
├── data/        # Raw and cleaned datasets
├── docs/        # Presentation (PDF)
├── notebooks/   # SBA.PY (cleaning) and credit_risk_model.py (regression)
├── power_bi/    # Power BI dashboard (.pbix)
├── sql/         # Analytical queries (risk_queries.sql)
├── README.md / README_ES.md
└── requirements.txt
```

Presentation: [docs/SBA_Commercial_Credit_Risk_Presentation.pdf](docs/SBA_Commercial_Credit_Risk_Presentation.pdf)

## How to Reproduce

1. Run `notebooks/SBA.PY` on `data/SBAcase.11.13.17.csv` to generate `SBA_Loans_Cleaned.csv`.
2. Import `data/SBA_Loans_Cleaned.csv` into SQLite as a table named `sba_loans_cleaned`.
3. Run the queries in `sql/risk_queries.sql`.
4. Install the libraries (`pip install -r requirements.txt`) and run `python notebooks/credit_risk_model.py`.

👤 Author: Agustín F. Sánchez · [LinkedIn](https://www.linkedin.com/in/agustin-f-sanchez-20a9202a2/)
