{% macro convert_to_snake_case(input) %}
{# ------------------------------------------------------------------
   • Inserts “_” between any [a-z0-9] followed immediately by an [A-Z]
   • Lower-cases the whole string
   • Removes every character **not** in [a-z0-9_]
   ------------------------------------------------------------------ #}

    {% set re = modules.re %}

    {# insert underscores **and** lower-case in a single step #}
    {% set underscored = re.sub('(?<=[a-z0-9])(?=[A-Z])', '_', input).lower() %}

    {# drop special characters #}
    {% set cleaned = re.sub('[^a-z0-9_]', '', underscored) %}

    {{ return(cleaned) }}
{% endmacro %}