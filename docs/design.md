# Design decisions

Why I built this pipeline the way I did.

## How it works
State and county files → Python → S3 → Snowflake → dbt → Power BI.
GitHub Actions runs it every Monday.

## Why I made these choices

**S3 keeps every week's raw file.** If I find a bug, I can rerun any old week.
Snowflake only holds the newest file, so running it twice gives the same result.

**dbt does the cleaning.** Every step is in SQL, tested, and easy to follow.
I kept my pandas version to double check it. Both give 6,172 licenses.

**A city list fixes bad spellings.** 81 messy city names map to 30 real
Broward cities. If a new spelling shows up, a test fails and tells me.

**Each tool only gets the access it needs.** Power BI can only read.
dbt can only reload the one table it needs. Passwords and keys live in
GitHub Secrets, not in the code.

**Power BI uses Import mode.** The data only changes once a week, so I don't
need live queries. Live queries would cost money on every click.

**I kept costs low.** Small warehouses that shut off after 60 seconds.
A whole month of building cost about 1.5 credits. A limit stops it at 5.

## What isn't perfect yet
- S3 uses a read-only key instead of a role. The role setup didn't work
  on the free AWS plan.
- Name matching can miss businesses, and electrical licenses aren't in the
  data. So "no license found" doesn't mean unlicensed.
- It reloads everything each week. That's fine now, but not at a bigger size.

## What I'd change if the data got 100× bigger
- Only load new or changed records
- Use a role for S3 instead of a key
- Use Airflow to manage the steps
- Run tests automatically on every code change