-- Singular (custom) test: fails if any sales row has negative revenue.
-- Returning >0 rows = test failure.
select order_item_id, net_revenue
from {{ ref('fct_sales') }}
where net_revenue < 0
