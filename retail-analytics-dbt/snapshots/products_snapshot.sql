{#
    SCD Type 2 snapshot: tracks historical changes to product attributes
    (e.g. price changes) over time. dbt manages dbt_valid_from / dbt_valid_to.
#}
{% snapshot products_snapshot %}
{{
    config(
        target_schema='snapshots',
        unique_key='product_id',
        strategy='check',
        check_cols=['unit_price', 'category', 'is_active']
    )
}}
select product_id, product_name, category, unit_price, is_active
from {{ ref('stg_products') }}
{% endsnapshot %}
