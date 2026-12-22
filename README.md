# Florida Contractor License Pipeline

## The problem
Contractors, and the businesses that market to them make the most money where
demand is high and competition is low. 
This pipeline shows the trades in Florida cities that are oversaturated,
revealing the open markets and real opportunities as a result.

## Data Sources
- DBPR contractor license files (main)
- U.S. Census API: population by city

## Status
- [x] Census API > Postgres (working)
- [x] DBPR license download
- [x] Cleaning and data quality tests
- [x] City cleaning and trade mapping
- [ ] Cloud: S3, Snowflake, dbt
- [ ] Weekly schedule and Power BI report

## How to run
1. `pip install -r requirements.txt`
2. Create `my_secrets.py` with `CENSUS_KEY` and `DB_PASSWORD`
3. `python pipeline.py`

