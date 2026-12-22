# Instacart 🛒

![Status](https://img.shields.io/badge/Status-Work%20in%20Progress-yellow?style=for-the-badge)
## Overview
The Instacart Market Basket dataset contains anonymized orders from an online grocery delivery service. Each customer has a history of orders, and each order contains a list of purchased products. 

## Tables

| Table | Description |
|---|---|
|`aisles ` | aisle ids and names |
|`departments`| department ids and names |
|`products`| product ids and names, linked to one aisle and one department|
|`orders `| one row per order: customer, order sequence, day and hour, days since previous order|
|`order_products_prior`| products in each customer's earlier orders|
|`order_products_train`| products in each customer's final train order|

## ER diagram
<img width="1242" height="604" alt="schema" src="https://github.com/user-attachments/assets/8d335584-7c08-4d54-8b55-5457d6ecdf27" />

### Assumptions & Data Notes
- **`order_dow` mapping:** The dataset documentation does not explicitly state which weekday `order_dow = 0` represents. Since order volume peaks on days `0` and `1` (consistent with a typical weekend peak for grocery delivery), this analysis assumes **`0 = Saturday`** and **`1 = Sunday`**.


## Progress & Roadmap
- [x] Database schema setup and data import
- [x] Data exploration and assumptions documentation
- [x] Customer behavior & reorder analysis (CTEs & window functions)
- [x] Query performance & optimization (`EXPLAIN ANALYZE`)
- [ ] Power BI dashboard
- [ ] Key findings and business recommendations
      
## Repository Structure
- `01_schema.sql` - Database schema definition and table creation
- `02_constraints.sql` - Primary keys, foreign keys, and integrity constraints
- `03_quality_checks.sql` - Data quality validation, null checks, and consistency audits
- `04_analysis.sql` - Exploratory data analysis (order volume, peak hours/days, product trends)
- `05_complex_queries.sql` - Advanced SQL queries using CTEs, joins, and window functions
- `06_repurchase_interval.sql` - Customer reorder behavior and repurchase interval analysis
- `07_optimization.sql` - Query performance tuning and execution plan analysis (`EXPLAIN ANALYZE`)
- `08_PowerBI_tables.sql` - Aggregated views/tables prepared for Power BI reporting
