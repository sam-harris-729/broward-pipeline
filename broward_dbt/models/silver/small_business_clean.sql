select
    business_id,
    legal_name,
    dba_name,
    naics_code,
    city,
    certification,
    sbe,
    {{ normalize_name('legal_name') }} as legal_key,
    {{ normalize_name('dba_name') }}   as dba_key
from {{ ref('stg_small_business') }}
where naics_code like '23%'