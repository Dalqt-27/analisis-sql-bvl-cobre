"""
scripts/seed_data.py
Extrae precios de mineras y el precio del cobre desde Yahoo Finance,
los valida, los guarda como CSV y los carga en la base de datos PostgreSQL.
"""

import yfinance as yf
import pandas as pd
import os
from sqlalchemy import create_engine
from dotenv import load_dotenv

load_dotenv()
# CONFIGURACIÓN 
DB_USER = "postgres"
DB_PASSWORD = os.getenv("DB_PASSWORD") 
DB_HOST = "localhost"
DB_PORT = "5432"
DB_NAME = "analisis_bvl_cobre"

FECHA_INICIO = "2024-01-01"
FECHA_FIN = "2026-12-01"

EMPRESAS = {
    "SCCO": {"nombre": "Southern Copper Corporation", "sector": "Minería"},
    "BVN":  {"nombre": "Compañía de Minas Buenaventura", "sector": "Minería"},
    "FCX":  {"nombre": "Freeport-McMoRan", "sector": "Minería"},
}

TICKER_COBRE = "HG=F"

# CONEXIÓN A LA BASE DE DATOS
engine = create_engine(f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}")

# TABLA DE EMPRESAS 
def construir_tabla_empresas():
    filas = [{"ticker": t, "nombre": info["nombre"], "sector": info["sector"]}
             for t, info in EMPRESAS.items()]
    return pd.DataFrame(filas)

# PRECIOS DE ACCIONES 
def extraer_precios_acciones():
    data_total = []
    for ticker in EMPRESAS.keys():
        print(f"Descargando datos de {ticker}...")
        datos = yf.download(ticker, start=FECHA_INICIO, end=FECHA_FIN, progress=False)
        if datos.empty:
            print(f"  -> Sin datos para {ticker}, se omite.")
            continue
        datos = datos.reset_index()
        datos["ticker"] = ticker
        datos = datos[["ticker", "Date", "Close", "Volume"]]
        datos.columns = ["ticker", "fecha", "precio_cierre", "volumen"]
        data_total.append(datos)
    return pd.concat(data_total, ignore_index=True)

# PRECIO DEL COBRE 
def extraer_precio_cobre():
    print("Descargando precio del cobre...")
    datos = yf.download(TICKER_COBRE, start=FECHA_INICIO, end=FECHA_FIN, progress=False)
    datos = datos.reset_index()
    datos = datos[["Date", "Close"]]
    datos.columns = ["fecha", "precio_libra"]
    return datos

# VALIDACIÓN BÁSICA 
def validar_datos(df, nombre_df):
    nulos = df.isnull().sum().sum()
    duplicados = df.duplicated().sum()
    print(f"[{nombre_df}] filas: {len(df)} | nulos: {nulos} | duplicados: {duplicados}")
    return df.dropna().drop_duplicates()

# GUARDAR CSV CRUDOS 
def guardar_csv(df, ruta):
    df.to_csv(ruta, index=False)
    print(f"Guardado: {ruta}")

# CARGA A POSTGRES 
def cargar_a_postgres(df_empresas, df_precios, df_cobre):
    df_empresas.to_sql("empresas", engine, if_exists="append", index=False)
    print("Tabla 'empresas' cargada.")

    empresas_db = pd.read_sql("SELECT empresa_id, ticker FROM empresas", engine)
    df_precios = df_precios.merge(empresas_db, on="ticker", how="left")
    df_precios = df_precios[["empresa_id", "fecha", "precio_cierre", "volumen"]]
    df_precios.to_sql("precios_acciones", engine, if_exists="append", index=False)
    print("Tabla 'precios_acciones' cargada.")

    df_cobre.to_sql("precios_cobre", engine, if_exists="append", index=False)
    print("Tabla 'precios_cobre' cargada.")

# ORQUESTACIÓN PRINCIPAL 
def main():
    df_empresas = construir_tabla_empresas()
    df_precios = validar_datos(extraer_precios_acciones(), "precios_acciones")
    df_cobre = validar_datos(extraer_precio_cobre(), "precios_cobre")

    guardar_csv(df_empresas, "data/raw/empresas.csv")
    guardar_csv(df_precios, "data/raw/precios_acciones.csv")
    guardar_csv(df_cobre, "data/raw/precios_cobre.csv")

    cargar_a_postgres(df_empresas, df_precios, df_cobre)
    print("Proceso completado.")

if __name__ == "__main__":
    main()