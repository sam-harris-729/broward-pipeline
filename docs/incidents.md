# Incident log (break-and-fix drills)

Practice incidents. I broke the pipeline on purpose, then found and fixed each problem.

| # | What broke | Symptom | How I found it | Fix | How to prevent it |
|---|---|---|---|---|---|
| 1 | CTE name typo in licenses_clean (`typo` vs `typos`) | dbt run: 1 error, 1 skipped; Gold licenses table not rebuilt | Read the last error: Snowflake said `SILVER.TYPO` doesn't exist, which pointed to a bad name in the model | Restored the file with git restore and reran | Errors come from Snowflake, not dbt, so read the Database Error first. dbt only skips downstream models, so Power BI kept showing the last good data |
| 2 | A city (Plantation) missing from the city seed | dbt run passed, but dbt test failed: 319 licenses with no in_broward flag | The not_null test on in_broward flagged the rows; 319 = Plantation's 320 minus 1 PLANTT license still mapped | Restored the seed with git, reran dbt seed and dbt test | Run can pass while data is wrong; tests catch it. In CI, a failed test stops the run and turns the badge red |
| 3 | Duplicate row in city seed (PLANTATION twice) | dbt run passed; licenses 6,172 → 6,491, businesses 343 → 362 | Unique tests failed: 319 duplicate licenses, 19 duplicate business IDs, all Plantation | Restored the seed with git, reran seed, run, test | A duplicate in a lookup table fans out joins. Row-count ranges can miss it; unique-key tests catch it |
