select occupation_code, license_number, licensee_name, count(*) as n
from {{ ref('licenses_clean') }}
group by occupation_code, license_number, licensee_name 
having count(*) > 1