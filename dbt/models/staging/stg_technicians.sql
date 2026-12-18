select technician_id::varchar as technician_id,
 trim(technician_name) as technician_name, trim(region) as region,
 trim(employment_status) as employment_status, _INGESTED_AT::timestamp_tz as ingested_at
from {{ source('raw','raw_technicians') }}
where technician_id is not null
