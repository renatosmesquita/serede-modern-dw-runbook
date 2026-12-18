{{ config(materialized='table') }}
select {{ surrogate_key('cost_center_id') }} as cost_center_key, cost_center_id,
 cost_center_name, region
from {{ ref('stg_cost_centers') }}
qualify row_number() over(partition by cost_center_id order by ingested_at desc)=1
