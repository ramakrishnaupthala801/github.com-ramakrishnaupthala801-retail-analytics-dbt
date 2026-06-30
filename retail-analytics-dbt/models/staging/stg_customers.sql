select
    customer_id,
    customer_name,
    segment,
    cast(signup_date as date) as signup_date
from {{ ref('raw_customers') }}
