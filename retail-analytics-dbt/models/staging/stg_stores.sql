select
    store_id,
    store_name,
    region,
    cast(opened_date as date) as opened_date
from {{ ref('raw_stores') }}
