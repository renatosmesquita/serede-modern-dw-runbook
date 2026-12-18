{{ config(materialized='table') }}
select {{ surrogate_key('technician_id') }} as technician_key, technician_id,
 technician_name, region, employment_status
from {{ ref('stg_technicians') }}
qualify row_number() over(partition by technician_id order by ingested_at desc)=1
