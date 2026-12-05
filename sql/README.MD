# Phase 2: SQL Modeling and Advanced Analytics

This stage of the project focuses on transforming cleaned match data into a high-performance Relational Database Schema (Star Schema) using PostgreSQL. The objective is to create a robust analytical layer optimized for Business Intelligence (Power BI) and deep statistical research.

---

## Data Architecture: The Star Schema
The implementation utilizes a Star Schema to separate stable entities (Dimensions) from transactional match performance (Facts). This architecture ensures data integrity and optimized filtering across multiple dimensions.

### 1. Fact Table: fact_player_match
* **Granularity:** 2 rows per match (one for the winner, one for the loser).
* **Purpose:** Centralizes all performance KPIs including aces, double faults, and break point statistics.
* **Optimization:** Implemented via a dual-perspective view, enabling seamless player-centric analysis where a single player can be filtered as both a winner and a loser.

### 2. Dimension Tables
* **dim_player:** Contains unique player attributes. Utilizes `DISTINCT ON` for row-level integrity.
* **dim_tournament:** Tournament metadata, including surface types and categorized levels (Grand Slam, Masters 1000, etc.).
* **dim_date:** A custom calendar spine generated via `generate_series` for advanced Time Intelligence.

---

## Advanced Metrics & Data Dictionary
To ensure full transparency in how player performance is calculated, all custom-engineered metrics (such as Dominance Ratio and Clutch Index) are fully documented.

**For detailed definitions of all tables, columns, and custom formulas, please refer to the [Data Dictionary](./data_dictionary.md).**

---

## Performance Optimization and Data Quality
The following technical optimizations were applied to ensure report responsiveness and data accuracy:

* **Indexing:** B-Tree indexes were created on `player_id`, `tourney_id`, and `tourney_date` to achieve sub-second query execution times.
* **Numeric Precision:** All calculations incorporate explicit `::numeric` casting to prevent floating-point errors.
* **Integrity Checks:** The final loading script includes a Data Quality section to validate relational consistency and prevent orphaned records.

---

## Project Structure
* `01_cleaning.sql` – Table initialization and primary data layer cleaning.
* `02_views_player_match.sql` – Transformation engine for percentage calculations and advanced metrics.
* `03_dimensions.sql` – Dimension table creation (`dim_player`, `dim_tournament`, `dim_date`).
* `04_fact_tables.sql` – Physical Star Schema fact table load (`fact_player_match`), indexing, and integrity validation.
* `05_analysis.sql` – Analytical SQL queries and exploratory aggregations.
* `data_dictionary.md` – Technical definitions for all database entities.

---

## Implementation Instructions
1. Execute the Cleaning script to prepare the base tables.
2. Execute the View script to establish the transformation logic.
3. Execute the Dimensions and Fact script to generate the physical model and apply indexes.
4. Connect the BI tool to the `fact_player_match` table and establish relationships with the `dim_` tables.