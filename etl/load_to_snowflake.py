"""Ingestão demonstrativa: CSV -> Snowflake RAW. Transformações analíticas pertencem ao dbt."""
import argparse, os
from pathlib import Path
from datetime import datetime, timezone
import pandas as pd
import snowflake.connector
from snowflake.connector.pandas_tools import write_pandas
from dotenv import load_dotenv

FILES = {
    "service_orders.csv": "RAW_SERVICE_ORDERS",
    "technicians.csv": "RAW_TECHNICIANS",
    "cost_centers.csv": "RAW_COST_CENTERS",
}

def main():
    load_dotenv()
    parser = argparse.ArgumentParser()
    parser.add_argument("--input-dir", default="data/raw")
    args = parser.parse_args()
    required = ["SNOWFLAKE_ACCOUNT", "SNOWFLAKE_USER", "SNOWFLAKE_PASSWORD",
                "SNOWFLAKE_WAREHOUSE", "SNOWFLAKE_DATABASE"]
    missing = [k for k in required if not os.getenv(k)]
    if missing:
        raise SystemExit("Variáveis ausentes: " + ", ".join(missing))

    conn = snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"], user=os.environ["SNOWFLAKE_USER"],
        password=os.environ["SNOWFLAKE_PASSWORD"], role=os.getenv("SNOWFLAKE_ROLE"),
        warehouse=os.environ["SNOWFLAKE_WAREHOUSE"],
        database=os.environ["SNOWFLAKE_DATABASE"],
        schema=os.getenv("SNOWFLAKE_SCHEMA", "RAW"))
    batch = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    try:
        with conn.cursor() as cur:
            cur.execute("""CREATE TABLE IF NOT EXISTS RAW.ETL_BATCH_AUDIT (
                BATCH_ID VARCHAR, SOURCE_FILE VARCHAR, TARGET_TABLE VARCHAR,
                ROW_COUNT NUMBER, LOADED_AT TIMESTAMP_TZ, STATUS VARCHAR)""")
        for filename, table in FILES.items():
            path = Path(args.input_dir) / filename
            if not path.exists():
                print(f"[SKIP] {path} não encontrado")
                continue
            df = pd.read_csv(path)
            df.columns = [c.upper() for c in df.columns]
            df["_BATCH_ID"] = batch
            df["_SOURCE_FILE"] = filename
            df["_INGESTED_AT"] = datetime.now(timezone.utc)
            ok, chunks, rows, _ = write_pandas(
                conn, df, table, database=os.environ["SNOWFLAKE_DATABASE"],
                schema=os.getenv("SNOWFLAKE_SCHEMA", "RAW"),
                auto_create_table=True, overwrite=False, quote_identifiers=False)
            status = "SUCCESS" if ok else "FAILED"
            with conn.cursor() as cur:
                cur.execute("""INSERT INTO RAW.ETL_BATCH_AUDIT
                    VALUES (%s,%s,%s,%s,CURRENT_TIMESTAMP(),%s)""",
                    (batch, filename, table, rows, status))
            print(f"[{status}] {filename}: {rows} registros, {chunks} chunks")
            if not ok:
                raise RuntimeError(f"Falha ao carregar {filename}")
    finally:
        conn.close()

if __name__ == "__main__":
    main()
