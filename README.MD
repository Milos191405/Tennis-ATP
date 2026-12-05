# ATP Tennis Analytics 2024 — End-to-End Data Pipeline & BI Dashboard

An end-to-end sports analytics project covering the **2024 ATP Tennis Season**, transforming raw match-level CSV data into a clean analytical dataset, a PostgreSQL Star Schema, and a 3-page dark-mode **Power BI (PBIP)** executive dashboard.

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Data Engineering & EDA** | Python, Pandas, NumPy, Jupyter Notebook |
| **Data Modeling & Analytics** | PostgreSQL, SQL (Star Schema, Views, Indexing, Window Functions) |
| **Business Intelligence** | Power BI Desktop (PBIP / TMDL / PBIR), DAX, Custom Dark JSON Theme |

---

## End-to-End Architecture

```text
Raw ATP CSV (Jeff Sackmann)
        │
        ▼
Phase 1: Python ETL & EDA  (notebooks/)
  • Anomaly detection (RET, W/O, DEF, ABD, invalid sets)
  • Cleaning & validation → data/clean/atp_matches_2024_clean.csv
        │
        ▼
Phase 2: PostgreSQL Star Schema  (sql/)
  • Dual-perspective player-match view & H2H view
  • Physical Star Schema: fact_player_match + dim_player, dim_tournament, dim_date
  • Custom KPIs: Dominance Ratio, Clutch Index, Efficiency Score
        │
        ▼
Phase 3: Power BI Executive Dashboard  (powerbi/)
  • 3-page interactive PBIP report (TMDL + PBIR)
  • Custom dark theme, Tornado Chart, dynamic H2H & Tour Avg benchmarks
```

---

## Project Phases & Documentation

Each phase has its own dedicated technical README:

### 1. [Python — Data Cleaning & Exploratory Analysis](./notebooks/README.MD)
- Detects and filters unfinished matches (`RET`, `W/O`, `DEF`, `ABD`), corrupted scores, and non-standard exhibitions (Davis Cup, Laver Cup, Next Gen Finals).
- Separates duration-specific analysis (`df_duration`) to account for tournaments with missing match lengths (Roland Garros, Olympic Games).
- Explores tournament structures, surface speeds, tie-break rates, ranking dominance, and 5-set comebacks.

### 2. [PostgreSQL — Star Schema & Advanced SQL Analytics](./sql/README.MD)
- Builds a Star Schema centered on `fact_player_match` (2 rows per match — winner & loser perspective) linked to `dim_player`, `dim_tournament`, and `dim_date`.
- Engineers advanced tennis KPIs (`dominance_ratio`, `clutch_index`, `break_save_pct`, `break_conversion_pct`) and a match-level `vw_head_to_head` view.
- Full schema and formula reference available in the [SQL Data Dictionary](./sql/data_dictionary.md).

### 3. [Power BI — Interactive Executive Dashboard](./powerbi/README.md)
- **Page 1 — Season Overview:** Tour-level KPIs (Total Matches, Upset Rate, Avg Match Duration, Straight Sets %), top 10 longest tournaments, surface distribution, top title winners, and upset rate by tournament level.
- **Page 2 — Player Performance:** Individual player KPIs, win rate by surface, Player vs. ATP Tour Average serve/break benchmarks, Grand Slam tournament results, and monthly ATP rank progression.
- **Page 3 — Head to Head:** Interactive 2-player matchup banner with live 2024 H2H record, Tornado Chart comparing 4 serve/pressure metrics in mutual matches, full mutual match history with set scores, and H2H win rate by surface.

---

## Dashboard Preview

> *Tip: Save 16:9 screenshots of your 3 Power BI pages into `powerbi/screenshots/` using the filenames below to display them directly on GitHub.*

- **Season Overview** — `powerbi/screenshots/01_season_overview.png`
- **Player Performance** — `powerbi/screenshots/02_player_performance.png`
- **Head to Head** — `powerbi/screenshots/03_head_to_head.png`

---

## Repository Structure

```text
Tennis ATP/
├── data/
│   ├── raw/                  # Original 2024 ATP CSV dataset
│   └── clean/                # Cleaned dataset ready for SQL ingestion
├── notebooks/                # Phase 1: Python ETL, EDA & notebooks/README.MD
├── exports/                  # Static HTML exports of Jupyter notebooks
├── sql/                      # Phase 2: PostgreSQL scripts, data dictionary & sql/README.MD
├── powerbi/                  # Phase 3: PBIP project (TMDL + PBIR), dark theme & powerbi/README.md
├── tennis_atp/               # Local archive of Jeff Sackmann's ATP datasets (for multi-season expansion)
└── README.MD                 # Project overview
```

---

## Roadmap
- [x] Phase 1: Python data cleaning & EDA (2024 season)
- [x] Phase 2: PostgreSQL Star Schema & custom KPIs
- [x] Phase 3: 3-page Power BI PBIP dashboard (Season Overview, Player Performance, Head to Head)
- [ ] Phase 4: Multi-season expansion (2015–2024) with Year-over-Year trends & historical rivalries

---

## Data Source
Match data is sourced from **Jeff Sackmann's** open-source [tennis_atp](https://github.com/JeffSackmann/tennis_atp) repository.
