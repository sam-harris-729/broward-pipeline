# Broward Contractor License Pipeline

![Weekly pipeline](https://github.com/sam-harris-729/broward-pipeline/actions/workflows/weekly_pipeline.yml/badge.svg)

**The question:** which construction trades and cities in Broward are crowded,
and where are the openings? A contractor or a business selling to contractors
could use this to decide where to compete or focus sales.

This pipeline pulls Florida's state license data every week, narrows it to
Broward County, and checks which county-certified small businesses hold a
state license.

## How it works

```mermaid
flowchart LR
    A["State license files (DBPR)"] --> C[Python]
    B["County small business list"] --> C
    C --> D["S3 (raw files by date)"]
    D --> E["Snowflake RAW"]
    E --> F["dbt (Silver + Gold)"]
    F --> G["Power BI dashboard"]
    H["GitHub Actions (every Monday)"] -. runs .-> C
```

1. Python downloads the state license files every week.
2. The raw files are saved to S3 in dated folders, so every week is kept.
3. Snowflake loads the newest file.
4. dbt cleans the data, fixes city names, matches businesses to licenses, and runs tests.
5. Power BI reads the final tables.

## Key findings

- **6,172 active construction licenses** in Broward (general, roofing, AC, plumbing).
- About **58% of Broward licenses are inactive**, so filtering to active matters.
- **Fort Lauderdale leads with 1,021 licenses.** After fixing city spellings,
  **Pompano Beach (501) moved to #2**, passing Hollywood (494).
- **143 of 343** certified construction businesses (41.7%) matched a state license.
- **Building businesses match at 60%, electrical and mechanical at 26%.**
  The state files don't include electrical licenses, so that gap is expected.
- Match rate by city ranges from **65% (Coral Springs) to 21% (Hollywood)**.

## Dashboard

![Overview](docs/images/powerbi_overview.png)
![License match](docs/images/powerbi_license_match.png)

## Tech stack

Python (pandas, boto3) · AWS S3 · Snowflake · dbt · GitHub Actions · Power BI

## Tests and automation

- **12 dbt tests** check for missing values, duplicates, valid trades,
  row counts, and new city spellings.
- **GitHub Actions** runs the full pipeline every Monday. If any step fails,
  the run stops and the badge turns red.
- **Cost limit:** a Snowflake resource monitor caps usage at 5 credits a month.
- **Secrets** live in GitHub Secrets, never in the code.
- **Tests:** 12 dbt tests run every time the pipeline runs. They check for missing values, duplicate licenses, valid trades and cities, and a row count that makes sense.

**Weekly schedule:** GitHub Actions runs the whole pipeline every Monday. If any step fails, the run stops, the badge turns red, and I get an email. The dashboard keeps last week's data until it's fixed.

**Freshness check:** Before each load, dbt checks when the raw table was last updated. If a weekly load was missed (more than 8 days), it warns me. It runs before the load because right after the load it would always pass.

**Pull request checks:** Every change goes through a pull request. GitHub runs `dbt build` into a separate `CI_PR` schema, so a bug never touches the real tables the dashboard uses. The main branch is locked until the check passes. I tested this by breaking a model on purpose: dbt showed 1 error, skipped the 8 steps that depended on it, and the merge button was blocked.

**Weekly history:** `license_history` is an incremental model that saves a snapshot of every active license each run. Running it twice in one day adds 0 rows, so there are no duplicates. `license_changes` compares the latest two weeks to show new and lapsed licenses by trade and city.

## How to run it locally

```bash
# Pipeline (Python 3.15)
source .venv/bin/activate
pip install -r requirements.txt
python pipeline.py

# dbt (Python 3.12, separate environment)
source .venv-dbt/bin/activate
cd broward_dbt
dbt seed
dbt run
dbt test
```

You'll need your own AWS keys and Snowflake account. Locally, keys go in a
`my_secrets.py` file (not committed). On GitHub, they come from repository secrets.

## What isn't perfect yet

- "No license found" doesn't mean unlicensed. Electrical licenses are missing,
  and name matching can miss (LLC vs Inc, DBA names).
- The weekly load empties the raw table before copying the new file. If the copy fails,
  the table stays empty until the next good run. A safer way is to load into a temporary
  table first, then swap it in.

## More detail

- [Design decisions](docs/design.md): why I built it this way
- [Data sources](docs/sources.md): where the data comes from and what the codes mean

## Data lineage (dbt docs)

How data flows from RAW to GOLD. Generated with `dbt docs generate`.

![dbt lineage graph](docs/images/lineage.png) 

