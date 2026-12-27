with snaps as (
    select distinct
        snapshot_date,
        dense_rank() over (order by snapshot_date desc) as week_rank
    from {{ ref('license_history') }}
),

this_week as (
    select h.*
    from {{ ref('license_history') }} h
    join snaps s on h.snapshot_date = s.snapshot_date
    where s.week_rank = 1
),

last_week as (
    select h.*
    from {{ ref('license_history') }} h
    join snaps s on h.snapshot_date = s.snapshot_date
    where s.week_rank = 2
),

new_licenses as (
    select t.trade, t.city, 'New' as change_type
    from this_week t
    left join last_week l
        on  t.occupation_code = l.occupation_code
        and t.license_number  = l.license_number
        and t.licensee_name   = l.licensee_name
    where l.license_number is null
        and exists (select 1 from last_week)
),

lapsed_licenses as (
    select l.trade, l.city, 'Lapsed' as change_type
    from last_week l
    left join this_week t
        on  l.occupation_code = t.occupation_code
        and l.license_number  = t.license_number
        and l.licensee_name   = t.licensee_name
    where t.license_number is null
        and exists (select 1 from last_week)
)

select change_type, trade, city, count(*) as licenses
from (
    select * from new_licenses
    union all
    select * from lapsed_licenses
)
group by change_type, trade, city