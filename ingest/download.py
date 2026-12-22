import requests
from pathlib import Path
from datetime import date

FILES = {"electrical": "https://www2.myfloridalicense.com/sto/file_download/extracts/lic08el.csv",
    "construction": "https://www2.myfloridalicense.com/sto/file_download/extracts//CONSTRUCTIONLICENSE_1.csv"}

def download_all():
    folder = Path("data/raw") / str(date.today())
    folder.mkdir(parents=True, exist_ok=True)

    for name, url in FILES.items():
        response = requests.get(url)
        response.raise_for_status()

        path = folder / f"{name}.csv"
        path.write_bytes(response.content)
        print(f"Saved {len(response.content):,} bytes to {path}")
if __name__ == "__main__":
    download_all()