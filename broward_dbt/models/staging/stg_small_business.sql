select
    businessid::varchar        as business_id,
    businesslegalname          as legal_name,
    businessdba                as dba_name,
    naicscode::varchar         as naics_code,
    cityname                   as city,
    certificationtypename      as certification,
    sbe
from {{ source('raw', 'small_business') }}