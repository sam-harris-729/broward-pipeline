with base as (
    select *
    from {{ ref('stg_construction_licenses') }}
    where county_code = '16'
      and secondary_status = 'A'
),

rules as (
    select
        license_number,
        licensee_name,
        occupation_code,
        -- same order as clean_city: spaces, ", FL", then FT./FORT.
        regexp_replace(
            regexp_replace(
                regexp_replace(upper(trim(city)), '\\s+', ' '),
            ',?\\s*FL$', ''),
        '^(FT\\.?|FORT\\.)\\s*', 'FORT ') as city
    from base
),

typos as (
    select
        license_number,
        licensee_name,
        occupation_code,
        case city
            when 'FORT LAUDEDALE'   then 'FORT LAUDERDALE'
            when 'FORT LAUDERALE'   then 'FORT LAUDERDALE'
            when 'FORT LAUDERDALEI' then 'FORT LAUDERDALE'
            when 'FORTLAUDERDALE'   then 'FORT LAUDERDALE'
            when 'PLANTATIN'        then 'PLANTATION'
            when 'N LAUDERDALE'     then 'NORTH LAUDERDALE'
            when 'LAUDERDALE-BY-THE-SE' then 'LAUDERDALE-BY-THE-SEA'
            when 'LAUDERDALE BY THESEA' then 'LAUDERDALE-BY-THE-SEA'
             when 'LAUDERDALE BY THE SE' then 'LAUDERDALE-BY-THE-SEA'
            else city
        end as city
    from rules
)

select
    license_number,
    licensee_name,
     coalesce(m.standard_city, city) as city,
    m.in_broward,
    case
        when occupation_code in ('CGC', 'RG') then 'general'
        when occupation_code in ('CCC', 'RC') then 'roofing'
        when occupation_code in ('CAC', 'RA') then 'ac'
        when occupation_code in ('CFC', 'RF') then 'plumbing'
    end as trade,
    occupation_code
from typos
left join {{ ref('city_map') }} m
    on typos.city = m.raw_city
where occupation_code in ('CGC','RG','CCC','RC','CAC','RA','CFC','RF')