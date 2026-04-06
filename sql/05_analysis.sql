-- analytical queries for 2024 atp season
-- fact_player_match has 2 rows per match (winner + loser)
-- use result = 'win' or count(*)/2 to avoid double counting
-- score is only available in vw_head_to_head

-- 1. surface analysis

select
    surface,
    count(*) filter (where result = 'win') as total_matches,
    round(avg(minutes)::numeric, 1) as avg_duration_min,
    round(
        count(*) filter (where is_straight_sets and result = 'win') * 100.0
        / nullif(count(*) filter (where result = 'win'), 0), 1
    ) as straight_sets_pct,
    round(
        count(*) filter (where is_upset and result = 'win') * 100.0
        / nullif(count(*) filter (where result = 'win'), 0), 1
    ) as upset_rate_pct
from fact_player_match
where minutes is not null
group by surface
order by avg_duration_min desc;

-- 2. player win rate (min 20 matches)

select
    player_name,
    player_country,
    count(*) as matches_played,
    sum(
        case
            when result = 'win' then 1
            else 0
        end
    ) as wins,
    round(
        avg(
            case
                when result = 'win' then 1.0
                else 0.0
            end
        ) * 100,
        1
    ) as win_rate_pct,
    rank() over (
        order by avg(
                case
                    when result = 'win' then 1.0
                    else 0.0
                end
            ) desc
    ) as rnk
from fact_player_match
group by
    player_name,
    player_country
having
    count(*) >= 20
order by rnk
limit 20;

-- 3. serve stats by result

select
    result,
    count(*) as matches,
    round(avg(first_serve_pct) * 100, 1) as avg_first_serve_pct,
    round(
        avg(first_serve_win_pct) * 100,
        1
    ) as avg_first_serve_win_pct,
    round(
        avg(second_serve_win_pct) * 100,
        1
    ) as avg_second_serve_win_pct,
    round(
        avg(total_serve_win_pct) * 100,
        1
    ) as avg_total_serve_win_pct,
    round(
        avg(break_conversion_pct) * 100,
        1
    ) as avg_break_conversion_pct,
    round(avg(break_save_pct) * 100, 1) as avg_break_save_pct
from fact_player_match
where
    svpt is not null
group by
    result
order by result;

-- 4. top servers (winners only, min 20 matches)

select
    player_name,
    count(*) as matches,
    round(avg(first_serve_pct) * 100, 1) as avg_first_serve_pct,
    round(avg(first_serve_win_pct) * 100, 1) as avg_first_serve_win_pct,
    round(avg(second_serve_win_pct) * 100, 1) as avg_second_serve_win_pct,
    round(avg(total_serve_win_pct) * 100, 1) as avg_total_serve_win_pct,
    round(avg(ace)::numeric, 1) as avg_aces,
    round(avg(df)::numeric, 1) as avg_double_faults
from fact_player_match
where result = 'win'
  and svpt is not null
group by player_name
having count(*) >= 20
order by avg_total_serve_win_pct desc
limit 20;

-- 5. upset rate by tournament level

select
    tourney_level,
    case tourney_level
        when 'G' then 'Grand Slam'
        when 'M' then 'Masters 1000'
        when 'A' then 'ATP 250/500'
        when 'F' then 'ATP Finals'
        else tourney_level
    end as level_name,
    count(*) filter (
        where
            result = 'win'
    ) as total_matches,
    count(*) filter (
        where
            is_upset
            and result = 'win'
    ) as upsets,
    round(
        count(*) filter (
            where
                is_upset
                and result = 'win'
        ) * 100.0 / nullif(
            count(*) filter (
                where
                    result = 'win'
            ),
            0
        ),
        1
    ) as upset_rate_pct
from fact_player_match
where
    player_rank is not null
    and opponent_rank is not null
group by
    tourney_level
order by upset_rate_pct desc;

-- 6. ranking accuracy by surface

select
    surface,
    count(*) filter (
        where
            result = 'win'
    ) as total_matches,
    count(*) filter (
        where
            result = 'win'
            and is_upset = false
    ) as favored_won,
    round(
        count(*) filter (
            where
                result = 'win'
                and is_upset = false
        ) * 100.0 / nullif(
            count(*) filter (
                where
                    result = 'win'
            ),
            0
        ),
        1
    ) as favored_win_pct
from fact_player_match
where
    player_rank is not null
    and opponent_rank is not null
group by
    surface
order by favored_win_pct desc;

-- 7. player surface breakdown (min 5 matches)

select
    player_name,
    surface,
    count(*) as matches,
    sum(
        case
            when result = 'win' then 1
            else 0
        end
    ) as wins,
    round(
        avg(
            case
                when result = 'win' then 1.0
                else 0.0
            end
        ) * 100,
        1
    ) as win_rate_pct
from fact_player_match
group by
    player_name,
    surface
having
    count(*) >= 5
order by player_name;

-- 8. break point efficiency (min 20 matches)

select
    player_name,
    count(*) as matches,
    round(
        avg(break_conversion_pct) * 100,
        1
    ) as avg_break_conversion_pct,
    round(avg(break_save_pct) * 100, 1) as avg_break_save_pct,
    round(
        (
            avg(break_conversion_pct) + avg(break_save_pct)
        ) / 2 * 100,
        1
    ) as combined_bp_score
from fact_player_match
where
    break_conversion_pct is not null
    and break_save_pct is not null
group by
    player_name
having
    count(*) >= 20
order by combined_bp_score desc
limit 15;