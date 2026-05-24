{{ config(
    materialized = 'table',
    schema = 'log',
    alias = 'transform_log'
) }}

select
  current_timestamp()   as log_timestamp_utc,-- TIMESTAMP
  cast(null as string)  as operation_id,     -- STRING
  cast(null as string)  as phase,            -- STRING
  cast(null as string)  as model_name,       -- STRING
  cast(null as string)  as schema_name,      -- STRING
  cast(null as string)  as catalog_name,     -- STRING
  cast(null as string)  as run_status,       -- STRING
  cast(null as bigint)  as affected_rows,    -- BIGINT
  cast(null as string)  as op,               -- STRING
  cast(null as string)  as op_metrics_json,  -- STRING
  cast(null as string)  as adapter_response, -- STRING
  cast(null as string)  as invocation_id     -- STRING
where false