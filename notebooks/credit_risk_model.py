"""
SBA loans (California real estate): logistic regression of default risk.

Goal: check whether the patterns seen in SQL (approval year, guarantee, company
size, loan term) survive when they are controlled at the same time.

Run from anywhere:  python notebooks/credit_risk_model.py
Requires: pandas, numpy, statsmodels
"""
from pathlib import Path

import numpy as np
import pandas as pd
import statsmodels.formula.api as smf

BASE = Path(__file__).resolve().parent.parent
df = pd.read_csv(BASE / "data" / "SBA_Loans_Cleaned.csv")

# Sanity checks: 2,099 loans, 686 defaults (32.7%)
print(df.shape)
print(df["IsDefault"].value_counts())

# --- Binary features (1 = yes, 0 = no) -----------------------------------
df["cohorte_crisis"] = df["ApprovalFY"].between(2005, 2008).astype(int)   # approved 2005-2008
df["micro"] = (df["NoEmp"] <= 5).astype(int)                              # 0 to 5 employees
# SBA_Guarantee_Pct has decimals (79.9987 is really 80), so no between(50, 79)
df["garantia_media"] = (
    (df["SBA_Guarantee_Pct"] >= 50) & (df["SBA_Guarantee_Pct"] < 80)
).astype(int)
df["log_monto"] = np.log(df["GrAppv"])   # loan amount on a log scale

# Checks against the SQL results: 1111 / 1364 / 1506
print(df[["cohorte_crisis", "micro", "garantia_media"]].sum())

# --- Model 1: three factors ----------------------------------------------
m1 = smf.logit("IsDefault ~ cohorte_crisis + micro + garantia_media", data=df).fit()
print(m1.summary())
print(np.exp(m1.params))          # odds ratios
print(np.exp(m1.conf_int()))      # 95% interval, in odds ratios

# --- Model 2: adding loan term (months) and loan amount -------------------
m2 = smf.logit(
    "IsDefault ~ cohorte_crisis + micro + garantia_media + Term + log_monto", data=df
).fit()
print(m2.summary())
print(np.exp(m2.params))
print(np.exp(m2.conf_int()))
