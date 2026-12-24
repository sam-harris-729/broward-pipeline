with license_names as (
    select distinct {{ normalize_name('dba_name') }} as name_key
    from {{ ref('stg_construction_licenses') }}
    where county_code = '16'
      and secondary_status = 'A'
),

valid_names as (
    select name_key
    from license_names
    where name_key not in ('', 'INDIVIDUAL')
)

select
    sb.business_id,
    sb.legal_name,
    sb.city,
    sb.naics_code,
    sb.certification,
    (sb.legal_key in (select name_key from valid_names)
     or (sb.dba_key <> '' and sb.dba_key in (select name_key from valid_names)))
        as is_licensed
from {{ ref('small_business_clean') }} sb