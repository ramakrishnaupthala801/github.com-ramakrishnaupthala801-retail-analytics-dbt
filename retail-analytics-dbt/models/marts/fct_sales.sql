{{
    config(
        materialized = 'incremental',
        unique_key   = 'order_item_id',
        on_schema_change = 'sync_all_columns'
    )
}}

with order_items as (
    select * from {{ ref('int_order_items_enriched') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
)

select
    oi.order_item_id,
    oi.order_id,
    o.customer_id,
    o.store_id,
    oi.product_id,
    oi.category,
    o.order_date,
    o.order_status,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    oi.net_revenue,
    o.updated_at
from order_items oi
inner join orders o on oi.order_id = o.order_id

{% if is_incremental() %}
    -- On incremental runs, only pull orders updated since the last load.
    where o.updated_at > (select coalesce(max(updated_at), '1900-01-01') from {{ this }})
{% endif %}
