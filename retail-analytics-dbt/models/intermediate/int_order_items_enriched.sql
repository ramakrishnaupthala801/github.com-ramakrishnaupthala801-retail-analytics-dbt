with items as (
    select * from {{ ref('stg_order_items') }}
),

products as (
    select * from {{ ref('stg_products') }}
)

select
    items.order_item_id,
    items.order_id,
    items.product_id,
    products.category,
    items.quantity,
    products.unit_price,
    items.discount_pct,
    round(
        items.quantity * products.unit_price * (1 - items.discount_pct / 100.0),
        2
    ) as net_revenue
from items
left join products on items.product_id::varchar = products.product_id::varchar
