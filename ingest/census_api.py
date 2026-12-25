import requests 
try:
    from my_secrets import CENSUS_KEY
except ImportError:
    CENSUS_KEY = None  # Census only runs locally
URL_API = "https://api.census.gov/data/2020/dec/pl"
PARAMS = {"get": "NAME,P1_001N", "for": "place:*", "in":"state:12", "key":CENSUS_KEY}

def extract_census():
    try:
         response = requests.get(URL_API, params=PARAMS)
         response.raise_for_status()
    except requests.exceptions.RequestException as e:
        print("Request failed:", type(e).__name__) 
        return None 
    return response.json()
