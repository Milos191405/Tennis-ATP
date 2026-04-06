# Data Dictionary - ATP 2024 Analytics Project

This document provides a detailed description of the tables and columns within the ATP 2024 SQL database. The schema follows a **Star Schema** design, optimized for tennis performance analysis.

---

## 1. Fact Table: `fact_player_match`
The central table containing performance metrics for each player in every match. Each match has two rows (one for the winner, one for the loser).

| Column | Data Type | Description |
| :--- | :--- | :--- |
| `match_id` | VARCHAR | Unique identifier for the match (Tourney ID + Match Number). |
| `player_id` | INT | Unique identifier for the player (FK to `dim_player`). |
| `tourney_id` | VARCHAR | Unique identifier for the tournament (FK to `dim_tournament`). |
| `tourney_date` | DATE | Start date of the tournament (FK to `dim_date`). |
| `match_result` | VARCHAR | Indicates if the player 'Won' or 'Lost' the match. |
| `ace` | INT | Number of aces served by the player. |
| `df` | INT | Number of double faults committed by the player. |
| `svpt` | INT | Total serve points played by the player. |
| `1stIn` | INT | Number of first serves made. |
| `1stWon` | INT | Number of first-serve points won. |
| `2ndWon` | INT | Number of second-serve points won. |
| `bpSaved` | INT | Number of break points saved. |
| `bpFaced` | INT | Total number of break points faced. |

### Engineered Metrics (Calculated Columns)
| Metric | Formula | Description |
| :--- | :--- | :--- |
| **Dominance Ratio** | `(% Return Pts Won) / (% Serve Pts Lost)` | Measures overall match control. Values > 1.20 indicate high dominance. |
| **Clutch Index** | `(BP Saved % + BP Converted %)` | Measures performance under high-pressure points. |
| **Efficiency Score** | `(Total Pts Won / Total Pts Played)` | Measures point-by-point efficiency regardless of the final score. |
| **1st Serve %** | `(1stIn / svpt)` | Accuracy of the first serve. |
| **BP Save %** | `(bpSaved / bpFaced)` | Success rate in defending break points. |

---

## 2. Dimension: `dim_player`
Contains descriptive attributes of the players.

| Column | Data Type | Description |
| :--- | :--- | :--- |
| `player_id` | INT (PK) | Unique ID from the original ATP dataset. |
| `player_name` | VARCHAR | Full name of the player. |
| `hand` | VARCHAR | Dominant hand (R = Right, L = Left, U = Unknown). |
| `ioc` | VARCHAR | Three-letter country code (e.g., SRB, ESP, USA). |
| `height` | INT | Player height in centimeters. |

---

## 3. Dimension: `dim_tournament`
Contains metadata about ATP tournaments.

| Column | Data Type | Description |
| :--- | :--- | :--- |
| `tourney_id` | VARCHAR (PK) | Unique tournament identifier. |
| `tourney_name` | VARCHAR | Official name of the tournament. |
| `surface` | VARCHAR | Court surface (Hard, Clay, Grass). |
| `draw_size` | INT | Number of players in the draw. |
| `tourney_level` | VARCHAR | Category (G = Grand Slam, M = Masters 1000, A = ATP 500/250). |

---

## 4. Dimension: `dim_date`
A custom calendar table to support Time Intelligence.

| Column | Data Type | Description |
| :--- | :--- | :--- |
| `full_date` | DATE (PK) | Unique date entry. |
| `year` | INT | Year of the match (2024). |
| `month_name` | VARCHAR | Full month name (e.g., 'January'). |
| `quarter` | INT | Calendar quarter (1-4). |
| `day_of_week` | VARCHAR | Name of the day (e.g., 'Monday'). |

---

## Data Integrity Rules
1. **Uniqueness:** `match_id` + `player_id` forms a unique composite key in the fact table.
2. **Referential Integrity:** All `player_id` and `tourney_id` in the Fact table must exist in their respective Dimension tables.
3. **Null Handling:** Performance stats are only calculated for matches where full point-by-point data is available (`has_stats` logic).