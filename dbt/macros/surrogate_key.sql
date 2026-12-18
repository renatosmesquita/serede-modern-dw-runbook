{% macro surrogate_key(field) %}
  md5(coalesce(cast({{ field }} as varchar), '_NULL_'))
{% endmacro %}
