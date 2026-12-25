{% macro load_raw(raw_date) %}

  {% do run_query("truncate table broward.raw.construction_licenses") %}

   {% do run_query(
      "copy into broward.raw.construction_licenses
       from @broward.raw.raw_stage/" ~ raw_date ~ "/construction.csv
       file_format = (format_name = 'broward.raw.dbpr_csv')"
  ) %}

  {% do log("Loaded RAW construction licenses for " ~ raw_date, info=True) %}

{% endmacro %}