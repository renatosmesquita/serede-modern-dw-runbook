select order_id, duration_minutes, order_value
from {{ ref('fact_service_order') }}
where duration_minutes < 0 or order_value < 0
