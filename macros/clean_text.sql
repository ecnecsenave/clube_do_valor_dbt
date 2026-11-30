{#- Remove espaços nas pontas e transforma string vazia em NULL.
    Usada em stg_transactions e stg_clients. -#}
{% macro clean_text(column_name) -%}
    nullif(trim(cast({{ column_name }} as varchar)), '')
{%- endmacro %}
