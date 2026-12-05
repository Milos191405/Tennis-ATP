# 🎾 ATP Tennis Season 2024 – Data Cleaning & Exploratory Analysis

This project provides a complete data cleaning workflow and exploratory analysis of the **ATP Tennis Season 2024** dataset.  
The goal is to transform the raw ATP match data into a clean, reliable analytical dataset and extract meaningful insights about tournaments, surfaces, match duration, tie-breaks, rankings, and comeback patterns.

---

## 📌 Data Source

This project uses publicly available ATP match data provided by **Jeff Sackmann**, from his open-source tennis analytics repository:

🔗 https://github.com/JeffSackmann

All raw match files originate from the `tennis_atp` dataset, which is widely used in academic research, sports analytics, and machine learning projects focused on tennis performance.

Special thanks to Jeff Sackmann for maintaining one of the most comprehensive and reliable tennis datasets available.

---

## 1. Load RAW Dataset

The analysis begins by loading the original ATP dataset and creating a working copy.

**Objectives:**
- Load the raw CSV file  
- Inspect structure (`shape`, `head`, `info`)  
- Preserve the raw dataset (`df_raw`) and work on a separate copy (`df`)

---

## 2. Detecting Anomalies in RAW Data

Before cleaning, the raw dataset is analyzed to identify structural issues.

### 2.1 Missing Values Overview
- Count missing values across all columns  
- Identify columns with the highest missing percentages  

### 2.2 Missing Minutes by Tournament
- Group by tournament  
- Identify tournaments with **100% missing match duration**  
  - Roland Garros  
  - Olympic Games  

### 2.3 Missing Score Values
- Detect empty score strings  
- Detect `NaN` score values  

### 2.4 Detecting Unfinished Matches
Matches ending with:
- RET (Retired)  
- W/O (Walkover)  
- DEF (Default)  
- ABD (Abandoned)

### 2.5 Detecting Invalid Sets
- Sets not starting with 6 or 7  
- Corrupted or non-standard score formats  

### 2.6 Detecting Impossible Set Counts
- Matches with more than 5 sets (invalid for ATP rules)  

---

## 3. Data Cleaning Pipeline

All cleaning steps are applied to the working dataset (`df`).

### 3.1 Convert Tournament Date
Convert `tourney_date` from integer format to `datetime`.

### 3.2 Keep Roland Garros & Olympic Games
These tournaments remain in the main dataset (`df_clean`) for all analyses **except match duration**, because both have 100% missing `minutes`.

### 3.3 Remove Non-Standard Competitions
Removed due to incompatible formats:
- Davis Cup  
- Laver Cup  
- Next Gen Finals  

### 3.4 Remove Matches with Missing or Empty Score
Ensures all matches have valid set results.

### 3.5 Remove Unfinished Matches
Removes RET, W/O, DEF, ABD.

### 3.6 Remove Invalid Sets
Removes matches with:
- Corrupted set strings  
- Impossible set structures  

### Reset Index
Ensures a clean, continuous index after filtering.

---

## 4. Final Clean Dataset

Two datasets are created:

### **df_clean**
Used for all analyses except match duration.

### **df_duration**
Used exclusively for match duration analysis.  
Contains only matches with valid `minutes`.

**Validation checks confirm:**
- No unfinished matches  
- No invalid set structures  
- No missing score values  
- Duration dataset contains only valid time entries  

---

## 5. Exploratory Data Analysis (EDA)

### 5.1 Tournament-Level Analysis
- Number of tournaments per category  
- Number of matches per tournament  

### 5.2 Surface Analysis
- Mean & median match duration by surface  
- BO3 vs BO5 comparisons  

### 5.3 Match Duration Analysis
- Longest tournaments  
- Shortest tournaments  
- Duration distribution  

### 5.4 Tie-Break Analysis
- Total tie-breaks  
- Tie-breaks by tournament  
- Surface impact  

### 5.5 Ranking Analysis
- How often the higher-ranked player wins  

### 5.6 Comeback Analysis (BO5)
- 0–2 → 3–2 comebacks  
- Comebacks by tournament  
- List of comeback matches  

---

## 6. Conclusions

The cleaning and EDA process successfully:

- Removed all invalid, unfinished, or corrupted matches  
- Preserved all valid ATP matches for 2024  
- Identified structural patterns across tournaments and surfaces  
- Analyzed match duration, tie-breaks, rankings, and comeback behavior  
- Prepared the dataset for SQL modeling, BI dashboards, and advanced analytics  

---

## 7. Next Steps

Potential extensions:

- SQL data model (star schema)  
- Power BI dashboard  
- Advanced analytics (upset rate, seed performance, serve/return efficiency)  

---

## 📁 Project Structure

TENNIS ATP/
│
├── data/
│   ├── raw/                         # Original ATP dataset (Jeff Sackmann)
│   │   └── atp_matches_2024.csv
│   ├── clean/                       # Fully cleaned datasets
│   │   └── atp_matches_2024_clean.csv
│
├── notebooks/
│   ├── 01_raw_eda_cleaning.ipynb    # RAW inspection, anomaly detection, cleaning pipeline
│   └── 02_eda_analysis.ipynb        # Exploratory Data Analysis (EDA)
│
├── exports/                         # HTML exports of notebooks 
│
├── sql/                             # Phase 2: PostgreSQL Star Schema & analytical scripts
│
├── powerbi/                         # Phase 3: Power BI PBIP model, theme & 3-page dashboard
│
├── tennis_atp/                      # Local copy of Jeff Sackmann dataset (optional)
│
└── README.md                        # Project documentation