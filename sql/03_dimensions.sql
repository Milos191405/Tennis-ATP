-- PURPOSE: Star schema dimension tables for ATP Analytics (Optimized)
-- AUTHOR: Milos
-- YEAR: 2024
--
-- UPDATES:
--   - Added TRIM to date strings (PostgreSQL padding fix)
--   - Integrated Efficiency Score (Total Points Won / Total Points Faced)
--   - Applied Professional Formatting

-- =========================================
-- DIM_PLAYER
-- =========================================
drop table if exists dim_player;

create table dim_player as
select distinct
    on (player_id) player_id,
    player_name,
    player_hand,
    player_country,
    -- Simple logic for active flag: played at least 1 match in 2024
    true as is_active_2024
from vw_player_matches
order by player_id;

-- =========================================
-- DIM_TOURNAMENT
-- =========================================
drop table if exists dim_tournament;

create table dim_tournament as
select distinct
    tourney_id,
    tourney_name,
    surface,
    tourney_level,
    case tourney_level
        when 'G' then 'Grand Slam'
        when 'F' then 'ATP Finals'
        when 'M' then 'Masters 1000'
        when 'A' then 'ATP 250 / ATP 500'
        else 'Other'
    end as tourney_level_name
from matches_clean;

-- =========================================
-- DIM_DATE (Applying TRIM and formatting fixes)
-- =========================================
drop table if exists dim_date;

create table dim_date as
select
    d::date                             as full_date,
    extract(year from d)::int           as year,
    extract(month from d)::int          as month,
    trim(to_char(d, 'Month'))           as month_name, -- Fixed whitespace padding
    trim(to_char(d, 'Mon'))             as month_short,
    extract(quarter from d)::int        as quarter,
    to_char(d, 'YYYY-MM')               as year_month,
    extract(dow from d)::int            as day_of_week,
    trim(to_char(d, 'Day'))             as day_name,   -- Fixed whitespace padding
    case
        when extract(dow from d) in (0, 6) then true
        else false
    end                                 as is_weekend
from generate_series(
    (select min(tourney_date) from matches_clean),
    (select max(tourney_date) from matches_clean),
    interval '1 day'
) d;

-- =========================================
-- FACT_PLAYER_MATCH (With Efficiency Score)
-- =========================================
drop table if exists fact_player_match;

create table fact_player_match as 
select 
    *,
    -- [NEW] Efficiency Score: Ratio of points won vs points played
    -- A score > 0.50 means the player won the majority of points in the match
    round(
        ((first_won + second_won + return_pts_won) * 1.0 / 
        nullif((svpt + return_pts_faced), 0))::numeric, 4
    ) as efficiency_score
from vw_player_matches;

-- Performance Tuning: Indexes
create index idx_fpm_player_id on fact_player_match (player_id);

create index idx_fpm_tourney_id on fact_player_match (tourney_id);

create index idx_fpm_tourney_date on fact_player_match (tourney_date);

create index idx_fpm_surface on fact_player_match (surface);

-- Final Validation
select
    player_name,
    round(
        avg(efficiency_score) * 100,
        1
    ) as avg_pts_won_pct,
    round(avg(dominance_ratio), 2) as avg_dr
from fact_player_match
group by
    1
having
    count(*) > 10
order by avg_pts_won_pct desc
limit 10;