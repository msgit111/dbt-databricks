{{ 
  config(
    tags = ['source', 'daily'],
    post_hook=[
        "{{ ensure_gold_na_row(this, is_scd=false) }}"
    ] 
  ) 
}}

WITH model AS (
  SELECT
  ta._account_skey,
  ta._account_bkey,
  ta.account,
  ta.sub_account,
  ta.account_name,
  -- Metadata
  ta._change_timestamp_utc,
{{ inserted_timestamp_utc('_gold') }}
FROM
  {{ ref('core__accountdummy') }} AS ta
WHERE
    ta._silver_is_current
)

SELECT 
    _account_skey,
    _account_bkey,
    _change_timestamp_utc,
    * EXCEPT(_account_skey, _account_bkey, _change_timestamp_utc)
FROM 
    model
