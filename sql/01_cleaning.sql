-- Create table

DROP TABLE IF EXISTS atp_matches_2024_clean;

CREATE TABLE atp_matches_2024_clean (
    tourney_id VARCHAR(20),
    tourney_name VARCHAR(255),
    surface VARCHAR(50),
    draw_size INT,
    tourney_level VARCHAR(10),
    tourney_date DATE,
    match_num INT,
    winner_id INT,
    winner_seed DOUBLE PRECISION,
    winner_entry VARCHAR(20),
    winner_name VARCHAR(255),
    winner_hand CHAR(1),
    winner_ht DOUBLE PRECISION,
    winner_ioc VARCHAR(10),
    winner_age DOUBLE PRECISION,
    loser_id INT,
    loser_seed DOUBLE PRECISION,
    loser_entry VARCHAR(20),
    loser_name VARCHAR(255),
    loser_hand CHAR(1),
    loser_ht DOUBLE PRECISION,
    loser_ioc VARCHAR(10),
    loser_age DOUBLE PRECISION,
    score VARCHAR(255),
    best_of INT,
    round VARCHAR(10),
    minutes DOUBLE PRECISION,
    w_ace DOUBLE PRECISION,
    w_df DOUBLE PRECISION,
    w_svpt DOUBLE PRECISION,
    w_1stIn DOUBLE PRECISION,
    w_1stWon DOUBLE PRECISION,
    w_2ndWon DOUBLE PRECISION,
    w_SvGms DOUBLE PRECISION,
    w_bpSaved DOUBLE PRECISION,
    w_bpFaced DOUBLE PRECISION,
    l_ace DOUBLE PRECISION,
    l_df DOUBLE PRECISION,
    l_svpt DOUBLE PRECISION,
    l_1stIn DOUBLE PRECISION,
    l_1stWon DOUBLE PRECISION,
    l_2ndWon DOUBLE PRECISION,
    l_SvGms DOUBLE PRECISION,
    l_bpSaved DOUBLE PRECISION,
    l_bpFaced DOUBLE PRECISION,
    winner_rank DOUBLE PRECISION,
    winner_rank_points DOUBLE PRECISION,
    loser_rank DOUBLE PRECISION,
    loser_rank_points DOUBLE PRECISION,
    sets VARCHAR(255),
    num_sets INT,
    unfinished BOOLEAN,
    invalid_set BOOLEAN
);

-- Clean data layer

DROP TABLE IF EXISTS matches_clean;

CREATE TABLE matches_clean AS
SELECT *
FROM atp_matches_2024_clean
WHERE
    score IS NOT NULL
    AND TRIM(score) <> ''
    AND score NOT LIKE '%RET%'
    AND score NOT LIKE '%W/O%'
    AND score NOT LIKE '%DEF%'
    AND score NOT LIKE '%ABD%'
    AND invalid_set = FALSE;

-- VALIDATION

SELECT
    COUNT(*) AS total_matches,
    COUNT(*) FILTER (
        WHERE
            minutes IS NULL
    ) AS missing_minutes,
    COUNT(*) FILTER (
        WHERE
            score IS NULL
    ) AS missing_scores,
    COUNT(DISTINCT tourney_name) AS total_tournaments,
    COUNT(DISTINCT winner_id) AS unique_players
FROM matches_clean;