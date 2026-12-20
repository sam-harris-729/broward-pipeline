import pandas as pd
from sqlalchemy import create_engine , URL
from ingest.census_api import extract_census
from my_secrets import DB_PASSWORD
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

def load(df):
    db_url = URL.create(
    "postgresql+psycopg2",
    username="postgres",
    password=DB_PASSWORD,
    host="localhost",
    port=5432,
    database="Gym",)
    engine = create_engine(db_url)
    df.to_sql("fl_population", engine, if_exists="replace", index=False)
    count = pd.read_sql("SELECT COUNT(*) FROM fl_population", engine)
    assert count.iloc[0,0] ==len(df), "Row count mismatch after load!" 
data = extract_census()
if data is None:
    exit() 
df = transform(data)
load(df)
print(f"loaded {len(df)} rows into fl_population")

