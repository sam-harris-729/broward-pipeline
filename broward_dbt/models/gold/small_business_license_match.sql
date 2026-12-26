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
),

matched as (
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
)

select
    *,
    case when is_licensed then 'Licensed' else 'No License Found' end as license_status,
    case
        when naics_code like '236%'  then 'Building'
        when naics_code like '2382%' then 'Electrical & Mechanical'
        else 'Specialty trade'
    end as business_group
from matched
