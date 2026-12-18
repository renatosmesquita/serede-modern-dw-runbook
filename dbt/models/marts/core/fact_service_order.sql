{{ config(materialized='incremental', unique_key='order_id', incremental_strategy='merge') }}
select o.order_id, to_number(to_char(o.order_date,'YYYYMMDD')) as date_key,
 t.technician_key, c.cost_center_key, p.product_key, o.order_status,
 1 as order_count, coalesce(o.duration_minutes,0) as duration_minutes,
 coalesce(o.order_value,0)::number(18,2) as order_value, o.batch_id, o.ingested_at
from {{ ref('int_service_orders') }} o
left join {{ ref('dim_technician') }} t using(technician_id)
left join {{ ref('dim_cost_center') }} c using(cost_center_id)
left join {{ ref('dim_product') }} p using(product_code)
{% if is_incremental() %}
where o.ingested_at > (select coalesce(max(ingested_at),'1900-01-01'::timestamp_tz) from {{ this }})
{% endif %}
