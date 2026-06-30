{#
    Converts an integer cents column to a numeric dollar amount.
    Demonstrates a reusable Jinja macro used across staging/marts.

    Usage:  {{ cents_to_dollars('unit_price_cents') }}  ->  unit_price_cents / 100.0
#}
{% macro cents_to_dollars(column_name, scale=2) %}
    round( ({{ column_name }} / 100.0)::numeric, {{ scale }} )
{% endmacro %}
