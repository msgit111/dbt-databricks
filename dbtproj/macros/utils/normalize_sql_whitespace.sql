{% macro normalize_sql_whitespace(sql_text) %}
    {{ return(
        sql_text
        | replace('\r', ' ')
        | replace('\n', ' ')
        | replace('\t', ' ')
        | replace('  ', ' ')
        | replace('  ', ' ')
        | replace('  ', ' ')
        | replace('  ', ' ')
        | trim
    ) }}
{% endmacro %}
