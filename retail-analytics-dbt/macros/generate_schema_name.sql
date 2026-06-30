{#
    Custom schema naming so models land in clean, predictable schemas
    (e.g. "staging", "marts") rather than dbt's default of
    <target_schema>_<custom_schema>. Common production pattern.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
