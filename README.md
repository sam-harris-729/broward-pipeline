# Florida Contractor License Pipeline

![Weekly pipeline](https://github.com/sam-harris-729/broward-pipeline/actions/workflows/weekly_pipeline.yml/badge.svg)

## The problem
Contractors, and the businesses that market to them make the most money where
demand is high and competition is low. 
This pipeline shows the trades in Florida cities that are oversaturated,
revealing the open markets and real opportunities as a result.

## Data Sources
- DBPR contractor license files (main)
- U.S. Census API: population by city

## Findings
- About 58% of Broward contractor licenses are inactive (21,834 total, 9,062 active)
- Validated against an earlier Excel analysis: within 2-6% for AC, roofing, and plumbing; the Excel "general" count had included inactive licenses
- Snapshots track change over time: Dec 20 > Dec 22, 0 new and 2 lapsed licenses

## Status
- [x] Census API > Postgres (working)
- [x] DBPR license download
- [x] Cleaning and data quality tests
- [x] City cleaning and trade mapping
- [x] Logging, with failures recorded in the log
- [x] Daily snapshots with new/lapsed license queries
- [x] Local scheduling with cron (tested)
- [x] Raw files backed up to AWS S3 (boto3, least-privilege IAM user)
- [x] dbt staging + Silver models in Snowflake (validated against pandas: 6,169 rows)
- [x] dbt tests (6 passing) + Gold model: licenses by trade and city 
- [x] Second source: Broward Small Business Directory, matched to licenses by cleaned name (143 of 343) 
- [x] Power BI dashboard on Snowflake (see dashboard below)
- [x] Weekly schedule (GitHub Actions)

## How to run
1. `pip install -r requirements.txt`
2. Create `my_secrets.py` with `CENSUS_KEY` and `DB_PASSWORD`
3. `python pipeline.py`

## Dashboard (Power BI)

Power BI Desktop imports the dbt models from Snowflake (BROWARD.SILVER)
through a read-only reporting user (REPORTER_ROLE, least privilege).

![Overview](docs/images/powerbi_overview.png)
![License match](docs/images/powerbi_license_match.png)

**Model:** star schema with two fact tables (fact_licenses, fact_small_business)
sharing a dim_city dimension. Measures live in a dedicated _Measures table.

**Key findings**
- 6,169 active construction licenses; the top 10 cities hold about 72%.
- 143 of 343 county-certified construction businesses (41.7%) matched a state license.
- Electrical & mechanical businesses match at 26%, because the state source
  has no electrical licenses (a coverage gap, not unlicensed work).
- Match rate ranges from about 65% (Coral Springs) to 21% (Hollywood).

**Caveats**
- "No license found" is not "unlicensed": electrical licenses are missing,
  and name matching can miss (LLC vs Inc, DBA names).
- dim_city has 81 values for about 31 cities (typos, abbreviations).
  A city-mapping seed in dbt is planned.