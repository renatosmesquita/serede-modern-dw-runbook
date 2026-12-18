select o.*, t.technician_name, t.region as technician_region,
 t.employment_status, c.cost_center_name, c.region as cost_center_region
from {{ ref('stg_service_orders') }} o
left join {{ ref('stg_technicians') }} t using (technician_id)
left join {{ ref('stg_cost_centers') }} c using (cost_center_id)
