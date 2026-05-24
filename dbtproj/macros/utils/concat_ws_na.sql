{% macro concat_ws_na(
    input_columns, 
    table_alias='',
    delimiter='~', 
    quote_columns=True,
    convert_variant_columns_to_json=False
) %}
    {# Build a COALESCE(<expr>, '#NA') for every element ---------------- 

        Parameters:
            input_columns,          list[str] | identifiers or single-quoted literals
            table_alias=''         optional alias to prefix identifiers              
            delimiter='~'          delimiter passed to Spark’s CONCAT_WS             
                quote_columns=True      if true → adapter.quote(col)
                convert_variant_columns_to_json=False
                        if true, wraps columns ending in
                        '__variant' with TO_JSON(...)
                                
    #}
    {% set pieces = [] %}

    {% for col in input_columns %}

        {# --------------------------------------------------------------
           Identify whether *col* is a literal or a column identifier.
           • A literal is anything that starts with a single quote.
           • Otherwise we treat it as a column name and (optionally) quote it.
        ---------------------------------------------------------------- #}
        {% if col is string and col.startswith("'") %}
            {# literal stays exactly as-is #}
            {% set fq = col %}
        {% else %}
            {% set col_str = col|string %}

            {% if '.' in col_str %}
                {# handle 'alias.column' #}
                {% set alias, col_name = col_str.split('.', 1) %}
                {% set fq = adapter.quote(alias) ~ '.' ~ adapter.quote(col_name) %}
                {% set base_col_name = col_name %}
            {% else %}
                {# plain column name, optionally with table_alias #}
                {% set fq = (table_alias ~ '.' if table_alias else '')
                        ~ (adapter.quote(col_str) if quote_columns else col_str) %}
                {% set base_col_name = col_str %}
            {% endif %}

            {% if convert_variant_columns_to_json and base_col_name.endswith('__variant') %}
                {% set fq = 'TO_JSON(' ~ fq ~ ')' %}
            {% endif %}
        {% endif %}


        {# Apply your whitespace-trimmer before adding to the list ------- #}
        {% set trimmed = trim_whitespace(fq) %}
        {% do pieces.append("COALESCE(NULLIF(" ~ trimmed ~ ", ''), '#NA')") %}
    {% endfor %}

    {{ return("CONCAT_WS('" ~ delimiter ~ "', " ~ pieces | join(', ') ~ ")") }}
{% endmacro %}
