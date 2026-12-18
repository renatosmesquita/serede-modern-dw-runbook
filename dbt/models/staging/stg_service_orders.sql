select
  order_id::varchar as order_id,
  technician_id::varchar as technician_id,
  cost_center_id::varchar as cost_center_id,
  product_code::varchar as product_code,
  to_date(order_date) as order_date,
  upper(trim(status)) as order_status,
  try_to_number(duration_minutes) as duration_minutes,
  try_to_decimal(order_value,18,2) as order_value,
  _BATCH_ID::varchar as batch_id,
  _INGESTED_AT::timestamp_tz as ingested_at
from {{ source('raw','raw_service_orders') }}
where order_id is not null
