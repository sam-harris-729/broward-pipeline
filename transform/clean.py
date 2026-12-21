import pandas as pd 


def clean_city(s):
    s = s.str.upper().str.strip()
    s = s.str.replace(r"\s+", " ", regex=True)          # collapse double spaces
    s = s.str.replace(r",?\s*FL$", "", regex=True)      # drop ", FL" / " FL"
    s = s.str.replace(r"^(FT\.?|FORT\.)\s*", "FORT ", regex=True)  # FT / FT. / FORT. -> FORT
    return s

TYPOS = {
    "FORT LAUDEDALE": "FORT LAUDERDALE",
    "FORT LAUDERALE": "FORT LAUDERDALE",
    "FORT LAUDERDALEI": "FORT LAUDERDALE",
    "FORTLAUDERDALE": "FORT LAUDERDALE",
    "PLANTATIN": "PLANTATION",
    "N LAUDERDALE": "NORTH LAUDERDALE",
    "LAUDERDALE-BY-THE-SE": "LAUDERDALE-BY-THE-SEA",
    "LAUDERDALE BY THESEA": "LAUDERDALE-BY-THE-SEA",
    "LAUDERDALE BY THE SE": "LAUDERDALE-BY-THE-SEA",
}

TRADES = {
    "CGC": "general", "RG": "general",
    "CCC": "roofing", "RC": "roofing",
    "CAC": "ac", "RA": "ac",
    "CFC": "plumbing", "RF": "plumbing",
}

COLS = [
    "board_number", "occupation_code", "licensee_name", "dba_name",
    "class_code", "address_1", "address_2", "address_3",
    "city", "state", "zip", "county_code", "license_number",
    "primary_status", "secondary_status", "original_licensure_date",
    "effective_date", "expiration_date", "blank", "renewal_period",
    "alternate_lic", "extra",
]

def transform_licenses(path):
    df = pd.read_csv(path, header=None, names=COLS, dtype=str)
    df = df[(df["county_code"] == "16") & (df["secondary_status"] == "A")].copy()
    df["city"] = clean_city(df["city"]).replace(TYPOS)
    df = df[df["occupation_code"].isin(TRADES.keys())].copy()
    df["trade"] = df["occupation_code"].map(TRADES)
    return df[["license_number", "licensee_name", "city", "trade", "occupation_code"]]