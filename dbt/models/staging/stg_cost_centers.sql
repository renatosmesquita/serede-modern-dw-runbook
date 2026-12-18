select cost_center_id::varchar as cost_center_id,
 trim(cost_center_name) as cost_center_name, trim(region) as region,
 _INGESTED_AT::timestamp_tz as ingested_at
from {{ source('raw','raw_cost_centers') }}
where cost_center_id is not null
