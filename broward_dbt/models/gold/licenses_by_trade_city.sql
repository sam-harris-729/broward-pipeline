select
    city,
    trade,
    count(*) as license_count
from {{ ref('licenses_clean') }}
group by city, trade
order by license_count desc