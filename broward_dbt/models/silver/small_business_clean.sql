select
    business_id,
    legal_name,
    dba_name,
    naics_code,
    coalesce(m.standard_city, city) as city,
    m.in_broward,
    certification,
    sbe,
    {{ normalize_name('legal_name') }} as legal_key,
     {{ normalize_name('dba_name') }}   as dba_key
from {{ ref('stg_small_business') }} s
left join {{ ref('city_map') }} m
    on s.city = m.raw_city
where naics_code like '23%'
