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