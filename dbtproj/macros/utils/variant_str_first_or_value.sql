{#
  Macro: variant_str_first_or_value(path_expr)

  Purpose:
    Read a value from a VARIANT path that may appear in different shapes,
    and return a STRING consistently.

  Supported input shapes at `path_expr`:
    1) Array-like               -> ["A", "B"]
    2) Object with value field  -> {"value": "A"} or {"value": ["A", "B"]}
    3) Scalar                   -> "A"

  Resolution order (first non-null wins):
    1) path_expr[0]
    2) path_expr:value[0]
    3) path_expr:value
    4) path_expr

  Notes:
    - Uses TRY_CAST to avoid hard failures on shape/type mismatches.
    - If multiple values exist, this macro intentionally picks the first.
      Use data tests to enforce single-valued paths when needed.

  Examples:
    -- WID can be scalar or array/object
    {{ variant_str_first_or_value('ledger_account_summary_reference:WID') }}

    -- Nested typed value
    {{ variant_str_first_or_value('ledger_account_summary_data:Account_Set_Reference:WID') }}

    -- Fallback across two paths
    COALESCE(
      {{ variant_str_first_or_value('ledger_account_summary_data:Ledger_Account_Summary_ID') }},
      {{ variant_str_first_or_value('ledger_account_summary_reference:Ledger_Account_Summary_ID') }}
    )
#}
{% macro variant_str_first_or_value(path_expr) %}
    COALESCE(
      TRY_CAST({{ path_expr }}[0] AS STRING),
      TRY_CAST({{ path_expr }}:value[0] AS STRING),
      TRY_CAST({{ path_expr }}:value AS STRING),
      TRY_CAST({{ path_expr }} AS STRING)
    )
{% endmacro %}