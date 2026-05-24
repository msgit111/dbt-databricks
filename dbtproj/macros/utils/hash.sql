{# -----------------------------------------------------------------------------
  hash  ▸  Return a deterministic hash (MD5, SHA1, etc.) across one or more
           columns, with sensible defaults for null-handling and quoting.

  PARAMETERS
  ----------
  columns        List[str]   – A list of column names to hash **in order**.
                               (defaults to an empty list so it never errors
                               if the caller accidentally passes nothing)

  quote_columns  bool        – If true (default) each column is wrapped in the
                               adapter’s quote character ( `, " or [] ) so the
                               macro is safe with mixed-case / special chars.

  hash_alg       str         – Any Spark-recognised hash function, e.g.
                               'MD5', 'SHA1', 'SHA2'.  Default is MD5 because
                               it’s compact and deterministic.

  convert_variant_columns_to_json  bool
                             – If true, columns ending with '__variant' are
                               wrapped in TO_JSON(...) before whitespace/null
                               normalization. Useful for pre_src hashing where
                               variant arrays/objects should hash by JSON text.

  BEHAVIOUR
  ----------
  • Each column is cast to STRING and wrapped in
      COALESCE(…,  '#NA')
    so NULLs never break the hash or make two rows compare unequal merely
    because one side is NULL.

  • CONCAT_WS('~', …) is used so the separator is explicit.  Without it,
    ('ab' , 'c') and ('a', 'bc') would hash to the same MD5 – this avoids
    that collision class.

  • Returns a single hash expression ready to drop into a SELECT.

  EXAMPLE
  -------
      {{ hash(['id', 'last_updated_ts']) }}              -- MD5
      {{ hash(['pk1','pk2'], hash_alg='SHA1') }}         -- SHA-1
      {{ hash(['col with space'], quote_columns=false) }}-- if you already quoted

 ----------------------------------------------------------------------------- #}
 {% macro hash(columns=[], quote_columns=true, hash_alg='MD5', convert_variant_columns_to_json=false) %}
   {{ hash_alg }}({{ concat_ws_na(columns, quote_columns=quote_columns, convert_variant_columns_to_json=convert_variant_columns_to_json) }})
{% endmacro %}