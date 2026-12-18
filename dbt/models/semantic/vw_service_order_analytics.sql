{{ config(materialized='view') }}
select f.order_id, d.date_day as order_date, d.year, d.quarter, d.month, d.month_name,
 t.technician_id, t.technician_name, t.region as technician_region,
 c.cost_center_id, c.cost_center_name, c.region as cost_center_region,
 p.product_code, p.product_name, f.order_status, f.order_count,
 f.duration_minutes, f.order_value
from {{ ref('fact_service_order') }} f
left join {{ ref('dim_date') }} d on f.date_key=d.date_key
left join {{ ref('dim_technician') }} t on f.technician_key=t.technician_key
left join {{ ref('dim_cost_center') }} c on f.cost_center_key=c.cost_center_key
left join {{ ref('dim_product') }} p on f.product_key=p.product_key
