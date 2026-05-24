{#
  Macro: variant_to_array(path_expr, default_empty=true)

  Purpose:
    Normalize a VARIANT path that may be an array or object into ARRAY<VARIANT>.

  Supported input shapes at `path_expr`:
    1) Array-like               -> [ {..}, {..} ]
    2) Object/map               -> {..}

  Notes:
    - Uses TRY_CAST to avoid hard failures on shape/type mismatches.
    - When the shape is neither array nor map, returns an empty array
      if default_empty=true, otherwise NULL.

  Examples:
    {{ variant_to_array('ledger_account_summary_data:Included_Ledger_Account_Reference') }}
    {{ variant_to_array('line_data:Worktags_Reference', default_empty=false) }}
#}
{% macro variant_to_array(path_expr, default_empty=true) %}
  CASE
    WHEN TRY_CAST({{ path_expr }} AS ARRAY<VARIANT>) IS NOT NULL
      THEN TRY_CAST({{ path_expr }} AS ARRAY<VARIANT>)
    WHEN TRY_CAST({{ path_expr }} AS MAP<STRING,VARIANT>) IS NOT NULL
      THEN ARRAY({{ path_expr }})
    {% if default_empty %}
    ELSE CAST(ARRAY() AS ARRAY<VARIANT>)
    {% else %}
    ELSE NULL
    {% endif %}
  END
{% endmacro %}
