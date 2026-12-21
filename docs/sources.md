# Data Sources

## DBPR Construction Licensees
- Link: https://www2.myfloridalicense.com/sto/file_download/extracts//CONSTRUCTIONLICENSE_1.csv
- Size: ~47.5 MB, updated 12/19/2026
- Format: text, quote/comma delimited 
- Includes: active, inactive and volunetarily inactive only
(null & void, delinquent and involuntarily inactive are excluded)

## DBPR Electrical Contractor Licensees
- Link:https://www2.myfloridalicense.com/sto/file_download/extracts/lic08el.csv 
- Size: ~4 MB, updated 12/19/2026
- Format and includes: same as above

## Columns (same layout for both files)
1. Board Number
2. Occupation Code
3. Licensee Name
4. Doing Business as Name
5. Class Code
6. Address Line 1
7. Address Line 2
8. Address line 3
9. City
10. State
11. Zip
12. County Code
13. License Number
14. Primary Status
15. Secondary Status
16. Original Licensure Date
17. Effective date
18. Expiration Date
19. Blank
20. Renewal Period
21. Alternate Lic#


## U.S. Census API
- Endpoint: https://api.census.gov/data/2020/dec/pl
- Field: P1_001N (total population), Florida places (state 12)
- Needs a free API key (kept in my_secrets.py)

## Validation
pandas matches Excel within 2–6% for AC, roofing and plumbing. Excel's general count 
(1,630) included inactive licenses. Filtering CGC by primary status C gives 1,627. The pipeline uses secondary status A (Active) for every trade

## Data notes
- DBPR file has an extra empty 22nd column (likely a trailing comma)
- Primary status: C = Current, P = Probation, S = Suspended
- Secondary status: A = Active, I = inactive, (pipeline filter on A)
- County codes: 16 = Broward. 23 = Dade, 52 = Marion
- Trade codes: CGC/RG general, CCC/RC roofing, CAC/RA AC, CFC/RF plumbing
- license_number is only unique within a trade. Unique key = occupation_code + license_number + licensee_name (one license can list two people, e.g. CCC 0057244)
- Some county-16 licenses have cities outside Broward (Boca Raton, Jacksonville), likely mailing addresses
- About 58% of Broward licenses are inactive (21,834 total > 9,062 active)

