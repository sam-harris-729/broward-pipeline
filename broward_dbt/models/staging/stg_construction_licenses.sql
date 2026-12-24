SELECT
license_number,
licensee_name,
dba_name,
occupation_code,
city,
county_code,
secondary_status
from {{ source('raw','construction_licenses') }}