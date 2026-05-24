{{ 
  config(
    tags=['source', 'daily']
  ) 
}}

WITH model (
    SELECT
        -- Versioning key
        {{ concat_ws_na(input_columns=["account","sub_account"]) }} AS _b_key,
        -- Bronze data
        CAST(account as STRING) as account, 
        CAST(sub_account as STRING) as sub_account, 
        CAST(account_name as STRING) as account_name,
        date_updated_utc,
        _execution_id,
        -- Metadata
        _change_timestamp_utc AS _change_timestamp_utc,
        _data_source,
        _bronze_is_current AS _silver_is_current      
    FROM 
        {{ ref('src__source__accountdummy') }}
    WHERE
        _bronze_is_current        

    {{ dev_limit_clause() }}
)

SELECT 
    -- Table keys
    {{ generate_silver_model_keys(prefix_to_remove='core__', is_scd=false) }},
    -- Change_timestamp
    _change_timestamp_utc,
    -- Data
    * EXCEPT(_business_key, _silver_is_current, _change_timestamp_utc),
    -- Versioning
    _silver_is_current
FROM 
    model