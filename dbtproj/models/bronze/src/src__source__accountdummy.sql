{{ config(
    tags=['src', 'source', 'daily']
) }}

WITH model AS (
    {{ generate_select_bronze_from_source(
        project='dbtproj',
        source_name='raw',
        table_name='e1__view_dummy'
    )}}
),
{{ deduplicate(
    input_cte       =   'model',
    output_cte      =   'deduplicated',
    change_col      =   '_source_row_hash',
    partition_col   =   '_versioning_key',
    order_col       =   '_change_timestamp_utc'
) }},
{{ flag_current(
    input_cte       =   'deduplicated',
    output_cte      =   'current_flagged',
    partition_col   =   '_versioning_key',
    order_col       =   '_change_timestamp_utc',
    flag_col        =   '_bronze_is_current'
) }},
{{ version_number(
    input_cte       =   'current_flagged',
    output_cte      =   'version_number',
    partition_col   =   '_versioning_key',
    order_col       =   '_change_timestamp_utc',
    version_col     =   '_bronze_version_number'
) }}

SELECT 
    * EXCEPT (previous_value, _change_timestamp_utc, _execution_id, _source_row_hash, _raw_inserted_utc, _data_source)
    , _data_source
    ,_change_timestamp_utc
    ,_source_row_hash
    ,_raw_inserted_utc    
    ,_execution_id
FROM version_number;