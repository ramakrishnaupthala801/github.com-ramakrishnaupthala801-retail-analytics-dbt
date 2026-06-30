with source as (
    select * from {{ ref('raw_products') }}
)

select
    product_id,
    product_name,
    category,
    unit_price_cents,
    {{ cents_to_dollars('unit_price_cents') }}  as unit_price,
    case when lower(is_active::varchar) = 'true' then true else false end as is_active
from source
