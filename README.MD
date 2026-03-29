# ATP Tennis Season 2024 – Data Cleaning & Analysis

---

## 1. Load RAW Dataset

U ovoj sekciji učitavamo originalni dataset i pravimo kopiju (`df_raw` → `df`).

**Ciljevi:**
- Učitati podatke
- Prikazati osnovne informacije (shape, kolone, tipovi)
- Ne menjati RAW dataset

---

## 2. EDA – Detecting Anomalies in RAW Data

U ovoj sekciji analiziramo *samo* df_raw kako bismo identifikovali sve anomalije pre čišćenja.

### 2.1 Missing Values Overview
- Ukupan broj missing vrednosti
- Missing po kolonama

### 2.2 Missing Minutes by Tournament
- Grupisanje po turnirima
- Identifikacija turnira sa 100% missing minutes (RG, Olympics)

### 2.3 Missing Score Values
- Prazni score stringovi
- NaN score vrednosti

### 2.4 Detecting Unfinished Matches (RET, W/O, DEF, ABD)
- Broj predaja
- Lista mečeva sa predajom

### 2.5 Detecting Invalid Sets
- Setovi koji ne sadrže 6 ili 7
- Nevalidni rezultati

### 2.6 Detecting Impossible Set Counts (e.g., 6 sets)
- Dokumentovanje anomalija u RAW datasetu

---

## 3. Data Cleaning Pipeline

U ovoj sekciji čistimo `df` (kopiju RAW podataka).

### 3.1 Remove Tournaments with Missing Minutes
- Uklanjanje Roland Garrosa i Olimpijskih igara

### 3.2 Remove Non-Standard Competitions
- Davis Cup
- Laver Cup
- Next Gen Finals

### 3.3 Remove Matches with Missing or Empty Score
- Uklanjanje mečeva bez rezultata

### 3.4 Remove Unfinished Matches
- RET, W/O, DEF, ABD

### 3.5 Remove Invalid Sets
- Setovi koji nisu regularni (bez 6 ili 7)

---

## 4. Create Final Clean Dataset (df_clean)

Ovde kreiramo finalni dataset koji se koristi za sve analize i SQL.

**Ciljevi:**
- Ukloniti sve anomalije
- Sačuvati samo regularne ATP mečeve
- Prikazati shape i info df_clean

---

## 5. Exploratory Analysis on Clean Data

Ovde radimo analize nad df_clean.

### 5.1 Tournament-Level Analysis
- Broj turnira po kategoriji
- Broj mečeva po turniru

### 5.2 Surface Analysis
- Median i mean trajanja po podlozi
- BO3 vs BO5 analiza

### 5.3 Match Duration Analysis
- Najduži turniri
- Najkraći turniri
- Distribucija vremena

### 5.4 Set Analysis (opciono)
- Distribucija broja setova
- BO3 vs BO5 poređenja

### 5.5 Game Analysis (opciono)
- Broj gemova po meču
- Korelacija sa trajanjem

### 5.6 Tiebreak Analysis (opciono)
- Učestalost tiebreakova
- Uticaj na trajanje meča

---

## 6. Conclusions

Ovde sumiraš:
- šta si očistio
- šta si otkrio
- šta dataset omogućava dalje (SQL, vizualizacije, modeli)

---

## 7. Next Steps (Optional)

- SQL modeliranje
- Power BI dashboard
- Napredne analize (upset rate, seed performance)