import requests
from pathlib import Path
from datetime import date

ELECTRICAL_URL = "https://www2.myfloridalicense.com/sto/file_download/extracts/lic08el.csv"

def download_electrical():
    folder = Path("data/raw") / str(date.today())
    folder.mkdir(parents=True, exist_ok=True)

    response = requests.get(ELECTRICAL_URL)
    response.raise_for_status()

    path = folder / "electrical.csv"
    path.write_bytes(response.content)
    print(f"Saved {len(response.content):,} bytes to {path}")

download_electrical()