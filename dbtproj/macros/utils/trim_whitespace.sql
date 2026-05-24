{% macro trim_whitespace(column_name) %}
    {# Build the SQL expression as a string #}
    {% set expr = "regexp_replace(" ~ column_name ~ ", '^\\\\s+|\\\\s+$', '')" %}

    --{{ log("trim_whitespace → " ~ expr) }}

    {{ return(expr) }}
{% endmacro %}