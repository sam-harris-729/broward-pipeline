{{ config(materialized='incremental') }}

select
    occupation_code,
    license_number,
    licensee_name,
    trade,
    city,
    in_broward,
    current_date() as snapshot_date
from {{ ref('licenses_clean') }}

{% if is_incremental() %}
  -- only add rows if today's snapshot isn't already saved
  where current_date() > (select max(snapshot_date) from {{ this }})
{% endif %}