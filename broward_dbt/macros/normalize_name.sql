{% macro normalize_name(col) %}
trim(regexp_replace(
  regexp_replace(
    regexp_replace(
      regexp_replace(
        ' ' || regexp_replace(upper(coalesce({{ col }}, '')), '[^A-Z0-9]+', ' ') || ' ',
      ' (CONSTR|CONST) ', ' CONSTRUCTION '),
    ' (LLC|L L C|INC|INCORPORATED|CORP|CORPORATION|CO|COMPANY|PA|P A|LTD|LP|PLLC) ', ' '),
  ' (LLC|L L C|INC|INCORPORATED|CORP|CORPORATION|CO|COMPANY|PA|P A|LTD|LP|PLLC) ', ' '),
'\\s+', ' '))
{% endmacro %}