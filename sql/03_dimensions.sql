-- Star schema dimension tables for Power BI.
-- dim_player: one row per unique player, stable attributes only.
-- dim_tournament: one row per tournament with level categorization.
-- dim_date: full calendar spine from first to last match date.


-- Dim_player

DROP TABLE IF EXISTS dim_player;

CREATE TABLE dim_player AS
SELECT DISTINCT
    ON (player_id) player_id,
    player_name,
    player_hand,
    player_country,
    TRUE AS is_active_2024
FROM vw_player_matches
ORDER BY player_id;

--Dim_tournament

DROP TABLE IF EXISTS dim_tournament;

CREATE TABLE dim_tournament AS
SELECT DISTINCT
    tourney_id,
    tourney_name,
    surface,
    tourney_level,
    CASE tourney_level
        WHEN 'G' THEN 'Grand Slam'
        WHEN 'F' THEN 'ATP Finals'
        WHEN 'M' THEN 'Masters 1000'
        WHEN 'A' THEN 'ATP 250 / ATP 500'
        ELSE 'Other'
    END AS tourney_level_name
FROM matches_clean;

-- Dim_date

DROP TABLE IF EXISTS dim_date;

CREATE TABLE dim_date AS
SELECT
    d::date AS full_date,
    EXTRACT(YEAR FROM d)::int AS year,
    EXTRACT(MONTH FROM d)::int AS month,
    TRIM(TO_CHAR(d, 'Month')) AS month_name,
    TRIM(TO_CHAR(d, 'Mon')) AS month_short,
    EXTRACT(QUARTER FROM d)::int AS quarter,
    TO_CHAR(d, 'YYYY-MM') AS year_month,
    EXTRACT(DOW FROM d)::int AS day_of_week,
    TRIM(TO_CHAR(d, 'Day')) AS day_name,
    CASE
        WHEN EXTRACT(DOW FROM d) IN (0, 6) THEN TRUE
        ELSE FALSE
    END AS is_weekend
FROM generate_series(
    (SELECT MIN(tourney_date) FROM matches_clean),
    (SELECT MAX(tourney_date) FROM matches_clean),
    INTERVAL '1 day'
) d;

--Fact_player_match

DROP TABLE IF EXISTS fact_player_match;

CREATE TABLE fact_player_match AS 
SELECT 
    *,
    /* * Efficiency Score Calculation:
     * Derived as total points won (Serve + Return) relative to total service points.
     */
    ROUND(
        ((first_won + second_won + break_converted) * 1.0 / 
        NULLIF(svpt, 0))::numeric, 4
    ) AS efficiency_score
FROM vw_player_matches;

-- Performance Optimization: Indexes

CREATE INDEX idx_fpm_player_id ON fact_player_match (player_id);

CREATE INDEX idx_fpm_tourney_id ON fact_player_match (tourney_id);

CREATE INDEX idx_fpm_tourney_date ON fact_player_match (tourney_date);

CREATE INDEX idx_fpm_surface ON fact_player_match (surface);

--Final validation

SELECT
    player_name,
    ROUND(
        AVG(efficiency_score) * 100,
        1
    ) AS avg_efficiency_pct,
    ROUND(AVG(dominance_ratio), 2) AS avg_dominance_ratio,
    ROUND(AVG(clutch_index), 2) AS avg_clutch_index,
    COUNT(*) AS match_count
FROM fact_player_match
GROUP BY
    1
HAVING
    COUNT(*) > 5
ORDER BY avg_efficiency_pct DESC
LIMIT 10;