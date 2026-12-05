# Phase 3: Business Intelligence & Executive Dashboard (Power BI)

This phase transforms the PostgreSQL Star Schema into an interactive, dark-mode **Power BI Project (PBIP)** designed for executive season monitoring, individual player diagnostics, and head-to-head matchup analysis for the **2024 ATP Tour**.

---

## Dashboard Pages

### 1. Season Overview
High-level executive view of the 2024 ATP Tour with `Tournament level` and `Surface` slicers:
- **KPI Cards:** Total Matches, Upset Rate, Average Match Duration, and Straight Sets %.
- **Avg Match Duration — Top 10 Tournaments:** Horizontal bar chart highlighting the most physically demanding events.
- **Matches by Surface:** Donut chart breaking down tour volume across Hard, Clay, and Grass.
- **Top Title Winners:** Table ranking the season's leading champions.
- **Upset Rate by Tournament Level:** Comparison of upset frequency across Grand Slams, Masters 1000, ATP 500, and ATP 250.

### 2. Player Performance
Deep-dive individual player analytics with `Player`, `Tournament level`, `Surface`, and `Round` slicers:
- **KPI Cards:** Win Rate, 1st Serve In %, 1st Serve Points Won %, and Break Point Save %.
- **Win Rate by Surface:** Surface-specific win percentage breakdown (Hard, Clay, Grass).
- **Player vs Tour Avg:** Clustered column comparison against ATP Tour averages across 4 core serve and pressure metrics (`1st serve in %`, `1st serve won %`, `Break save %`, `Break convert %`).
- **Grand Slam Results:** Structured tournament-by-tournament breakdown (Australian Open, Roland Garros, Wimbledon, US Open) with color-coded surfaces and W-L records.
- **Rank Progression by Month:** Line chart tracking ATP ranking movement throughout the 2024 season.

### 3. Head to Head
Interactive player-vs-player comparison with `Player 1`, `Player 2`, `Tournament level`, and `Surface` slicers:
- **Hero Matchup Banner:** Displays both players' names, nationalities, last H2H rankings, and live 2024 H2H record, framed with color-coded player accents (`#378ADD` for Player 1, `#D85A30` for Player 2).
- **Stat Comparison (Tornado Chart):** Side-by-side comparison of Player 1 vs Player 2 across `1st serve in %`, `1st serve won %`, `Break save %`, and `Break convert %` calculated exclusively from their mutual matches.
- **Mutual Matches 2024:** Match history table showing `Tournament`, `Surface` (color-coded), `Round`, `Winner` (color-coded by player), and `Score`.
- **H2H Win Rate by Surface:** 100% stacked bar chart breaking down mutual wins across Hard, Clay, and Grass.

---

## Semantic Model & DAX Architecture

The report is stored in **PBIP (Power BI Project)** format using **TMDL** (Tabular Model Definition Language) and **PBIR** (Enhanced Report Format) for clean Git version control.

### Tables & Relationships
- **`fact_player_match`** — Central fact table (2 rows per match: player & opponent perspective).
- **`dim_player`**, **`dim_tournament`**, **`dim_date`** — Star Schema dimension tables connected via single-direction many-to-one relationships.
- **`vw_head_to_head`** — Match-level view linked via `match_id`, used to pull official set-by-set `score` values via `RELATED()`.
- **`Player2`** — Disconnected calculated table (`SELECTCOLUMNS(dim_player, ...)`) enabling independent Player 2 selection on the Head to Head page without conflicting with `dim_player` filters.
- **`Serve_Labels`** — Disconnected parameter table (`Stat`, `Sort`) powering both the *Player vs Tour Avg* chart and the *H2H Stat Comparison* Tornado Chart.

### Key DAX Patterns
- **Tour Benchmarks:** `CALCULATE(..., ALL(dim_player))` to compare any selected player against the full ATP Tour baseline while respecting surface and tournament filters.
- **Symmetric Head-to-Head Filtering:** Uses `REMOVEFILTERS(dim_player)` combined with explicit `player_id` and `opponent_id` predicates (`H2H_P1`, `H2H_P2`, `H2H_Stat_P1`, `H2H_Stat_P2`) so both players' metrics stay synchronized across all slicers.
- **Dynamic Match Table & Formatting:** `H2H_Match_Winner`, `H2H_Match_Score`, and `H2H_Winner_Color` dynamically isolate mutual matches and apply player-specific conditional formatting.

---

## Visual Design System

Styled with a custom JSON theme ([atp_dark_theme.json](./atp_dark_theme.json)):
- **Canvas / Card Background:** `#0F1117` / `#161A24` with subtle `#2A2D3A` borders (`6px` radius).
- **Player Accent Colors:** `#378ADD` (Player 1) vs `#D85A30` (Player 2).
- **Surface Palette:** Hard `#378ADD`, Clay `#EF9F27`, Grass `#97C459`.
- **Typography:** `Segoe UI` with consistent `20px` outer margins and `16px` grid gaps across all 3 pages (`1280 × 720`).

---

## Folder Structure

```text
powerbi/
├── ATP Tennis.pbip                 # Power BI Project entry point (open in Power BI Desktop)
├── ATP Tennis.Report/              # PBIR report definition (3 pages, visuals, custom theme)
├── ATP Tennis.SemanticModel/       # TMDL semantic model (tables, relationships, DAX measures)
├── ATP Tennis.pbix                 # Packaged binary report snapshot
├── atp_dark_theme.json             # Custom dark-mode Power BI theme
└── README.md                       # Phase 3 documentation
```

## How to Open
1. Ensure PostgreSQL is running with the `Tennis_atp` database populated via [Phase 2 (SQL)](../sql/README.MD).
2. Open `ATP Tennis.pbip` in **Power BI Desktop** (latest version with PBIP/PBIR support enabled).
3. Click **Refresh** if you have updated the underlying database.
