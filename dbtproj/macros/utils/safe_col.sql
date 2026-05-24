{% macro safe_col(col_name) %}
    {# Always wrap the identifier in back-ticks (or the target-database
       quoting character via adapter.quote).  #}
    {# {{ return(adapter.quote(col_name|string)) }} #}
    {# Only quote if the column name contains non-word characters or starts with a digit #}
    {% set needs_quote = not col_name.isidentifier() or col_name[0].isdigit() %}
    {% if needs_quote %}
        {{ return(adapter.quote(col_name|string)) }}
    {% else %}
        {{ return(col_name) }}
    {% endif %}    
{% endmacro %}