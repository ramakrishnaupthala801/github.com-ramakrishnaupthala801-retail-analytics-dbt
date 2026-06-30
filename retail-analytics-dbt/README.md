# Retail Analytics with dbt

A production-style [dbt](https://www.getdbt.com/) project that transforms raw retail data into **trusted, tested, analytics-ready marts**. It demonstrates the analytics-engineering workflow end to end — layered modeling, data-quality testing, reusable macros, incremental loading, slowly-changing dimensions, and auto-generated lineage docs — and runs on **Snowflake**, **Databricks**, or **DuckDB** (zero-setup, local).

The layered design intentionally mirrors a **medallion (Bronze → Silver → Gold) architecture**:

```
 seeds (raw)            staging                 intermediate              marts
 ───────────            ───────────             ─────────────             ─────────────
 raw_orders        →    stg_orders         ┐                         ┌→   dim_products
 raw_order_items   →    stg_order_items    ├→  int_order_items_  →  fct_sales (incr.) →  agg_daily_store_sales
 raw_products      →    stg_products       │     enriched            │
 raw_stores        →    stg_stores         │                        ├→   dim_stores
 raw_customers     →    stg_customers      ┘                        └→   dim_customers

   BRONZE                SILVER                  SILVER                    GOLD
 (raw landing)      (clean, typed, 1:1)     (business logic)       (conformed, trusted)
```

## What this project demonstrates

| Capability | Where to look |
|---|---|
| **Layered modeling** (staging → intermediate → marts) | `models/` |
| **Sources & seeds** as the raw layer | `seeds/`, `models/staging/_staging.yml` |
| **Schema tests** (`unique`, `not_null`, `relationships`, `accepted_values`) | `models/**/_*.yml` |
| **Range test** via `dbt_utils.accepted_range` | `models/staging/_staging.yml` |
| **Singular (custom) test** | `tests/assert_fct_sales_revenue_non_negative.sql` |
| **Reusable Jinja macro** (`cents_to_dollars`) | `macros/cents_to_dollars.sql` |
| **Custom schema naming** | `macros/generate_schema_name.sql` |
| **Incremental model** (only loads new/updated rows) | `models/marts/fct_sales.sql` |
| **SCD Type 2 snapshot** (tracks price history) | `snapshots/products_snapshot.sql` |
| **Data-quality quarantine** of dirty source rows | `models/staging/stg_order_items.sql` |
| **CI** that builds + tests on every push | `.github/workflows/dbt_ci.yml` |
| **Lineage & docs** | `dbt docs generate && dbt docs serve` |

## Data model

The marts layer follows a star schema: a central **`fct_sales`** fact (one row per order line item, with `net_revenue`) surrounded by **`dim_products`**, **`dim_stores`**, and **`dim_customers`**. **`agg_daily_store_sales`** is the curated table a BI tool (Power BI / Tableau / Looker) would consume.

## Quick start (local, no warehouse needed)

```bash
# 1. Install dbt with the DuckDB adapter (zero external setup)
pip install dbt-duckdb

# 2. Point dbt at the local DuckDB target
cp profiles.example.yml ~/.dbt/profiles.yml      # then set target: duckdb

# 3. Install packages, load seeds, build models, run tests — all in one
dbt deps --target duckdb
dbt build --target duckdb

# 4. Explore the lineage graph and docs in your browser
dbt docs generate --target duckdb
dbt docs serve
```

`dbt build` runs seeds, models, snapshots, and tests in dependency order. A green run means every model compiled and every data-quality test passed.

## Running on Snowflake or Databricks

The project is warehouse-agnostic. Fill in credentials in `~/.dbt/profiles.yml` (see `profiles.example.yml`) and run:

```bash
dbt build --target snowflake      # or:  dbt build --target databricks
```

## Testing the incremental model

```bash
dbt build --target duckdb                       # full initial load
# ...add or update rows in seeds/raw_orders.csv...
dbt seed --target duckdb
dbt run --select fct_sales --target duckdb      # only new/updated orders are processed
```

## Project layout

```
retail-analytics-dbt/
├── dbt_project.yml          # project config + layered materializations
├── packages.yml             # dbt_utils dependency
├── profiles.example.yml     # Snowflake / Databricks / DuckDB targets
├── seeds/                   # raw CSV data (the "Bronze" landing zone)
├── models/
│   ├── staging/             # Bronze → Silver: clean, typed, 1:1 with sources
│   ├── intermediate/        # Silver: business logic, joins (ephemeral)
│   └── marts/               # Gold: conformed facts & dimensions
├── macros/                  # reusable Jinja
├── snapshots/               # SCD Type 2 history
├── tests/                   # singular data tests
└── .github/workflows/       # CI: dbt build + test on every push
```

## Why I built it

I work day-to-day in medallion lakehouse architectures on Azure Databricks and Delta Lake. This project applies the same layering, governance, and data-quality discipline through dbt's analytics-engineering workflow — staging/intermediate/marts in place of Bronze/Silver/Gold, declarative tests in place of hand-rolled validation, and `dbt docs` lineage in place of a catalog.

---

**Rama Krishna Upthala** · Data Engineer
[LinkedIn](https://www.linkedin.com/in/rama-krishna-upthala-a04a41311) · [GitHub](https://github.com/ramakrishnaupthala801)
