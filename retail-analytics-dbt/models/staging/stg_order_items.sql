with source as (
    select * from {{ ref('raw_order_items') }}
)

select
    order_item_id,
    order_id,
    product_id,
    quantity,
    discount_pct
from source
-- Quarantine dirty rows at the Bronze->Silver boundary:
where product_id is not null
  and product_id != ''
  and quantity > 0
