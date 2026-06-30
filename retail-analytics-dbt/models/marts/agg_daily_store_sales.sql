with sales as (
    select * from {{ ref('fct_sales') }}
)

select
    order_date                              as sales_day,
    store_id,
    count(distinct order_id)                as orders,
    sum(quantity)                           as units_sold,
    round(sum(net_revenue), 2)              as gross_revenue,
    round(sum(case when order_status = 'returned' then net_revenue else 0 end), 2) as returned_revenue
from sales
group by order_date, store_id
