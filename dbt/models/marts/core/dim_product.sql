{{ config(materialized='table') }}
select {{ surrogate_key('product_code') }} as product_key, product_code, product_name
from {{ ref('product_mapping') }}
