-- Creates the raw table, loads data from CSV,
-- and produces matches_clean as the filtered working dataset.
-- Validation query confirms data integrity after cleaning.

drop table if exists atp_matches_2024_clean cascade;

create table atp_matches_2024_clean (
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

copy atp_matches_2024_clean
from 'C:/atp_matches_2024_clean.csv'
with (
        format csv,
        header true,
        delimiter ',',
        quote '"',
        escape '"'
    );

drop table if exists matches_clean;

create table matches_clean as
select *
from atp_matches_2024_clean
where
    score is not null
    and trim(score) <> ''
    and score not like '%RET%'
    and score not like '%W/O%'
    and score not like '%DEF%'
    and score not like '%ABD%'
    and invalid_set = false
    and unfinished = false;

select
    count(*) as total_matches,
    count(*) filter (
        where
            minutes is null
    ) as missing_minutes,
    count(*) filter (
        where
            score is null
    ) as missing_scores,
    count(distinct tourney_name) as total_tournaments,
    count(distinct winner_id) as unique_players
from matches_clean;