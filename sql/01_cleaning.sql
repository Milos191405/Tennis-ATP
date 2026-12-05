-- create raw table
DROP TABLE IF EXISTS atp_matches_2024_clean CASCADE;

CREATE TABLE atp_matches_2024_clean (
    tourney_id varchar(50),
    tourney_name varchar(255),
    surface varchar(50),
    draw_size int,
    tourney_level varchar(10),
    tourney_date date,
    match_num int,
    winner_id int,
    winner_seed double precision,
    winner_entry varchar(50),
    winner_name varchar(255),
    winner_hand varchar(10),
    winner_ht double precision,
    winner_ioc varchar(10),
    winner_age double precision,
    loser_id int,
    loser_seed double precision,
    loser_entry varchar(50),
    loser_name varchar(255),
    loser_hand varchar(10),
    loser_ht double precision,
    loser_ioc varchar(10),
    loser_age double precision,
    score varchar(255),
    best_of int,
    round varchar(20),
    minutes double precision,
    w_ace double precision,
    w_df double precision,
    w_svpt double precision,
    w_1stin double precision,
    w_1stwon double precision,
    w_2ndwon double precision,
    w_svgms double precision,
    w_bpsaved double precision,
    w_bpfaced double precision,
    l_ace double precision,
    l_df double precision,
    l_svpt double precision,
    l_1stin double precision,
    l_1stwon double precision,
    l_2ndwon double precision,
    l_svgms double precision,
    l_bpsaved double precision,
    l_bpfaced double precision,
    winner_rank double precision,
    winner_rank_points double precision,
    loser_rank double precision,
    loser_rank_points double precision,
    sets text,
    num_sets int,
    unfinished boolean,
    invalid_set boolean
);

-- load data from csv
COPY atp_matches_2024_clean
FROM 'C:/atp_matches_2024_clean.csv'
WITH (
        FORMAT CSV,
        HEADER TRUE,
        DELIMITER ',',
        QUOTE '"',
        ESCAPE '"'
    );

-- create cleaned dataset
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
    AND invalid_set = FALSE
    AND unfinished = FALSE;

-- validation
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

SELECT * FROM matches_clean