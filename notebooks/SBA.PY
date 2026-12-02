from pathlib import Path

import numpy as np
import pandas as pd

BASE = Path(__file__).resolve().parent.parent

# 1. Cargar el dataset original
df = pd.read_csv(BASE / "data" / "SBAcase.11.13.17.csv", low_memory=False)

# 2. Resumen de nulos y duplicados
print("=== RESUMEN DE NULOS Y DUPLICADOS ===")
nulls_summary = pd.DataFrame({
    'Nulos': df.isnull().sum(),
    'Porcentaje_%': (df.isnull().sum() / len(df)) * 100,
})
print(nulls_summary[nulls_summary['Nulos'] > 0])
print(f"\nFilas duplicadas exactas: {df.duplicated().sum()}\n")

# 3. Tratamiento de nulos
# Eliminamos las filas donde falta el estado del préstamo o la fecha de desembolso (solo ~3 filas)
df = df.dropna(subset=['MIS_Status', 'DisbursementDate'])

# Rellenamos nulos en Bank y BankState
df['Bank'] = df['Bank'].fillna('Desconocido')
df['BankState'] = df['BankState'].fillna('Desconocido')

# 4. Variable objetivo (1 = Default / castigado, 0 = pagado)
df['IsDefault'] = np.where(df['MIS_Status'] == 'CHGOFF', 1, 0)

# 5. Limpieza de monedas (texto con '$' o comas -> número)
currency_cols = ['DisbursementGross', 'BalanceGross', 'ChgOffPrinGr', 'GrAppv', 'SBA_Appv']

for col in currency_cols:
    df[col] = pd.to_numeric(
        df[col].astype(str).str.replace('$', '', regex=False).str.replace(',', '', regex=False),
        errors='coerce'
    )

# 6. Feature engineering (nuevas variables de negocio)

# A. Cobertura de la garantía estatal (%)
df['SBA_Guarantee_Pct'] = (df['SBA_Appv'] / df['GrAppv']) * 100

# B. Sector industrial (primeros 2 dígitos del código NAICS)
df['Sector_Code'] = df['NAICS'].astype(str).str[:2]

sector_map = {
    '11': 'Agro/Caza/Pesca',
    '21': 'Minería/Petróleo',
    '22': 'Utilities (Luz/Agua)',
    '23': 'Construcción',
    '31': 'Manufactura',
    '32': 'Manufactura',
    '33': 'Manufactura',
    '42': 'Comercio Mayorista',
    '44': 'Comercio Minorista',
    '45': 'Comercio Minorista',
    '48': 'Transporte',
    '49': 'Transporte',
    '51': 'Información/Tech',
    '52': 'Finanzas/Seguros',
    '53': 'Bienes Raíces',
    '54': 'Servicios Profesionales',
    '55': 'Gestión de Empresas',
    '56': 'Servicios Administrativos',
    '61': 'Educación',
    '62': 'Salud/Asistencia Social',
    '71': 'Arte/Entretenimiento',
    '72': 'Alojamiento/Restaurantes',
    '81': 'Otros Servicios',
    '92': 'Administración Pública',
}

df['Sector'] = df['Sector_Code'].map(sector_map).fillna('Otros/No Especificado')

# C. Empleos creados + conservados por el préstamo
df['CreateJob'] = df['CreateJob'].fillna(0)
df['RetainedJob'] = df['RetainedJob'].fillna(0)
df['Total_Jobs_Impacted'] = df['CreateJob'] + df['RetainedJob']

# 7. Exportar CSV limpio para SQL
df.to_csv(BASE / "data" / "SBA_Loans_Cleaned.csv", index=False)
print("\n¡Proceso finalizado con éxito! Archivo 'SBA_Loans_Cleaned.csv' guardado.")