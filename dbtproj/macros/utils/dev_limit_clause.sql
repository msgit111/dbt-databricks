{% macro dev_limit_clause() %}
    {%- if target.name == 'dev' -%}
        LIMIT {{ var('dev_sample_limit') }}
    {%- endif -%}
{% endmacro %}