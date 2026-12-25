import pandas as pd
from sqlalchemy import create_engine , URL
from ingest.census_api import extract_census
import os

try:
    from my_secrets import DB_PASSWORD
except ImportError:
    DB_PASSWORD = None  # not needed in the cloud run

ON_GITHUB = os.getenv("GITHUB_ACTIONS") == "true"
from transform.clean import transform_licenses
from tests.checks import check_licenses 
from sqlalchemy import text, inspect 
from pathlib import Path
from ingest.download import download_all
from ingest.upload_s3 import upload_raw 
import logging
logging.basicConfig(level=logging.INFO, 
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.FileHandler("pipeline.log"), 
    logging.StreamHandler(),],)
log = logging.getLogger(__name__)

# Settings
MY_AREA = ["Plantation","Davie", "Sunrise", "Fort Lauderdale", "Weston", "Coral Springs"]



def transform(data):
    df = pd.DataFrame(data[1:], columns=data[0])
    df["P1_001N"] = pd.to_numeric(df["P1_001N"])
    df = df.rename(columns={"NAME": "city", "P1_001N": "population"})
    df["city"] = df["city"].str.split(",").str[0]
    df["city"] = df["city"].str.replace(r" (city|town|village|CDP)$", "", regex=True)
    local = df[df["city"].isin(MY_AREA)]
    local = local[local["place"] != "57450"]
    assert local["city"].is_unique, "Duplicate city names!"
    assert len(local) ==6, "Expected 6 cities"
    return local

def load(df, table):
    engine = get_engine()
    df.to_sql(table, engine, if_exists="replace", index=False)
    count = pd.read_sql(f"SELECT COUNT(*) FROM  {table}", engine)
    assert count.iloc[0, 0] == len(df), f"Row count mismatch in {table}!"

def get_engine():
    db_url = URL.create("postgresql+psycopg2", 
    username="postgres", password=DB_PASSWORD,
    host="localhost", port=5432, database="Gym")
    return create_engine(db_url)

def load_snapshots(df, table, load_date):
    engine = get_engine()
    with engine.begin() as conn:
        if inspect(conn).has_table(table):
            conn.execute(text(f"DELETE FROM {table} WHERE load_date = :d"), {"d": load_date})
        df.to_sql(table, conn, if_exists="append", index=False)
    log.info(f"Snapshot {load_date}: {len(df)} rows in {table}")

def main():
    log.info("Pipeline started")
    download_all()
    log.info("Downloads complete")

    if not ON_GITHUB:  # Census -> Postgres is the local-only path
        data = extract_census()
        if data is None:
            log.error("Census extract failed, stopping")
            raise SystemExit(1)
        pop = transform(data)
        log.info(f"Census: {len(pop)} rows transformed")
        load(pop, "fl_population")

    RAW_DATE = max(p.name for p in Path("data/raw").iterdir()
                if p.is_dir() and p.name[0].isdigit())
    log.info(f"Using newest raw folder: {RAW_DATE}")
    upload_raw(RAW_DATE)
    log.info("Raw files backed up to S3")

    lic = transform_licenses(f"data/raw/{RAW_DATE}/construction.csv")
    lic["load_date"] = RAW_DATE
    log.info(f"Licenses: {len(lic)} rows after cleaning")
    check_licenses(lic)  # quality gate runs everywhere

    if not ON_GITHUB:
        load_snapshots(lic, "license_snapshots", RAW_DATE)

    log.info(f"Pipeline finished: {len(lic)} license rows")

if __name__ == "__main__":
    try:
        main()
    except Exception:
        log.exception("Pipeline failed")
        raise SystemExit(1)


