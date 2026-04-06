# ATP Tennis Analytics 2024: End-to-End Data Pipeline

This project implements a comprehensive data engineering and analytics workflow for the ATP 2024 Tennis Season. The solution demonstrates a full-stack data approach, transforming raw match-level data into actionable insights through three distinct phases: Python-based ETL, SQL Relational Modeling, and Power BI Visualization.

## Project Architecture

### 1. Data Engineering and Cleaning (Python)
The initial phase focuses on data ingestion and rigorous cleaning. Key operations include standardization of attributes, anomaly detection (unfinished matches, invalid scores), and preparation for database ingestion.

### 2. SQL Modeling and Advanced Analytics (PostgreSQL)
The second phase involves the design and implementation of a Star Schema.
* **Modeling:** Separation into Fact and Dimension tables for BI optimization.
* **Engineering:** Development of custom KPIs like Dominance Ratio and Clutch Index.
* **Documentation:** Comprehensive technical documentation provided in the [SQL Data Dictionary](./sql/data_dictionary.md).

### 3. Business Intelligence (Power BI) - Upcoming
The final phase focuses on executive reporting, surface-specific analysis, and head-to-head performance tracking using the structured SQL layer.

## Repository Structure
```text
TENNIS-ATP-2024/
├── data/           # Raw and processed CSV datasets
├── notebooks/      # Python scripts for ETL and EDA
├── sql/            # Database schema, data dictionary, and analytical scripts
├── powerbi/        # Power BI model files (In progress)
└── README.md       # Project overview