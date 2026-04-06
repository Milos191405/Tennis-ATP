-- VIEW: vw_player_matches
-- PURPOSE: Converts match-level data into player-level rows (2 per match)
-- AUTHOR: Milos
-- YEAR: 2024
-- NOTES:
-- - Handles serve/break KPIs
-- - Straight sets logic for BO3/BO5
-- - Upset detection based on ranking (with NULL handling)
-- - Added Advanced Metrics: Dominance Ratio & Clutch Index (Fixed Numeric Casting)

DROP VIEW IF EXISTS vw_player_matches CASCADE;

CREATE VIEW vw_player_matches AS
/* ============================ WINNER ROW ============================ */
SELECT
    CONCAT(tourney_id, '_', match_num) AS match_id,
    tourney_id,
    tourney_name,
    tourney_level,
    tourney_date,
    EXTRACT(
        YEAR
        FROM tourney_date
    ) AS match_year,
    EXTRACT(
        MONTH
        FROM tourney_date
    ) AS match_month,
    surface,
    round,
    best_of,
    minutes,
    num_sets,
    winner_id AS player_id,
    winner_name AS player_name,
    winner_hand AS player_hand,
    winner_age AS player_age,
    winner_ioc AS player_country,
    COALESCE(winner_rank, 999) AS player_rank,
    winner_rank_points AS player_rank_points,
    loser_id AS opponent_id,
    loser_name AS opponent_name,
    COALESCE(loser_rank, 999) AS opponent_rank,
    'win' AS result,
    w_ace AS ace,
    w_df AS df,
    w_svpt AS svpt,
    w_1stIn AS first_in,
    w_1stWon AS first_won,
    w_2ndWon AS second_won,
    l_bpFaced AS break_chances,
    (l_bpFaced - l_bpSaved) AS break_converted,
    w_bpFaced AS break_faced,
    w_bpSaved AS break_saved,

-- Serve percentages
CASE WHEN w_svpt > 0 THEN ROUND((w_1stIn * 1.0 / w_svpt)::numeric, 4) END AS first_serve_pct,
    CASE WHEN w_1stIn > 0 THEN ROUND((w_1stWon * 1.0 / w_1stIn)::numeric, 4) END AS first_serve_win_pct,
    CASE WHEN (w_svpt - w_1stIn) > 0 THEN ROUND((w_2ndWon * 1.0 / (w_svpt - w_1stIn))::numeric, 4) END AS second_serve_win_pct,
    CASE WHEN w_svpt > 0 THEN ROUND(((w_1stWon + w_2ndWon) * 1.0 / w_svpt)::numeric, 4) END AS total_serve_win_pct,

-- Break percentages
CASE WHEN l_bpFaced > 0 THEN ROUND(((l_bpFaced - l_bpSaved) * 1.0 / l_bpFaced)::numeric, 4) END AS break_conversion_pct,
    CASE WHEN w_bpFaced > 0 THEN ROUND((w_bpSaved * 1.0 / w_bpFaced)::numeric, 4) END AS break_save_pct,

-- Advanced Analytics: Dominance Ratio & Clutch Index
ROUND(
        ((CASE WHEN l_svpt > 0 THEN ((l_svpt - l_1stWon - l_2ndWon) * 1.0 / l_svpt) ELSE 0 END) / 
        NULLIF(CASE WHEN w_svpt > 0 THEN ((w_svpt - w_1stWon - w_2ndWon) * 1.0 / w_svpt) ELSE 0 END, 0))::numeric, 4
    ) AS dominance_ratio,
    ROUND(
        (CASE WHEN w_bpFaced > 0 THEN (w_bpSaved * 1.0 / w_bpFaced) ELSE 0.5 END + 
         CASE WHEN l_bpFaced > 0 THEN ((l_bpFaced - l_bpSaved) * 1.0 / l_bpFaced) ELSE 0.5 END)::numeric, 4
    ) AS clutch_index,

-- Match flags
CASE
    WHEN best_of = 3
    AND num_sets = 2 THEN TRUE
    WHEN best_of = 5
    AND num_sets = 3 THEN TRUE
    ELSE FALSE
END AS is_straight_sets,
CASE
    WHEN COALESCE(winner_rank, 999) > COALESCE(loser_rank, 999) THEN TRUE
    ELSE FALSE
END AS is_upset
FROM matches_clean
UNION ALL

/* ============================ LOSER ROW ============================ */
SELECT
    CONCAT(tourney_id, '_', match_num) AS match_id,
    tourney_id,
    tourney_name,
    tourney_level,
    tourney_date,
    EXTRACT(
        YEAR
        FROM tourney_date
    ) AS match_year,
    EXTRACT(
        MONTH
        FROM tourney_date
    ) AS match_month,
    surface,
    round,
    best_of,
    minutes,
    num_sets,
    loser_id AS player_id,
    loser_name AS player_name,
    loser_hand AS player_hand,
    loser_age AS player_age,
    loser_ioc AS player_country,
    COALESCE(loser_rank, 999) AS player_rank,
    loser_rank_points AS player_rank_points,
    winner_id AS opponent_id,
    winner_name AS opponent_name,
    COALESCE(winner_rank, 999) AS opponent_rank,
    'loss' AS result,
    l_ace AS ace,
    l_df AS df,
    l_svpt AS svpt,
    l_1stIn AS first_in,
    l_1stWon AS first_won,
    l_2ndWon AS second_won,
    w_bpFaced AS break_chances,
    (w_bpFaced - w_bpSaved) AS break_converted,
    l_bpFaced AS break_faced,
    l_bpSaved AS break_saved,

-- Serve percentages
CASE WHEN l_svpt > 0 THEN ROUND((l_1stIn * 1.0 / l_svpt)::numeric, 4) END AS first_serve_pct,
    CASE WHEN l_1stIn > 0 THEN ROUND((l_1stWon * 1.0 / l_1stIn)::numeric, 4) END AS first_serve_win_pct,
    CASE WHEN (l_svpt - l_1stIn) > 0 THEN ROUND((l_2ndWon * 1.0 / (l_svpt - l_1stIn))::numeric, 4) END AS second_serve_win_pct,
    CASE WHEN l_svpt > 0 THEN ROUND(((l_1stWon + l_2ndWon) * 1.0 / l_svpt)::numeric, 4) END AS total_serve_win_pct,

-- Break percentages
CASE WHEN w_bpFaced > 0 THEN ROUND(((w_bpFaced - w_bpSaved) * 1.0 / w_bpFaced)::numeric, 4) END AS break_conversion_pct,
    CASE WHEN l_bpFaced > 0 THEN ROUND((l_bpSaved * 1.0 / l_bpFaced)::numeric, 4) END AS break_save_pct,

-- Advanced Analytics: Dominance Ratio & Clutch Index
ROUND(
        ((CASE WHEN w_svpt > 0 THEN ((w_svpt - w_1stWon - w_2ndWon) * 1.0 / w_svpt) ELSE 0 END) / 
        NULLIF(CASE WHEN l_svpt > 0 THEN ((l_svpt - l_1stWon - l_2ndWon) * 1.0 / l_svpt) ELSE 0 END, 0))::numeric, 4
    ) AS dominance_ratio,
    ROUND(
        (CASE WHEN l_bpFaced > 0 THEN (l_bpSaved * 1.0 / l_bpFaced) ELSE 0.5 END + 
         CASE WHEN w_bpFaced > 0 THEN ((w_bpFaced - w_bpSaved) * 1.0 / w_bpFaced) ELSE 0.5 END)::numeric, 4
    ) AS clutch_index,

-- Match flags
CASE
    WHEN best_of = 3
    AND num_sets = 2 THEN TRUE
    WHEN best_of = 5
    AND num_sets = 3 THEN TRUE
    ELSE FALSE
END AS is_straight_sets,
CASE
    WHEN COALESCE(loser_rank, 999) > COALESCE(winner_rank, 999) THEN TRUE
    ELSE FALSE
END AS is_upset
FROM matches_clean;