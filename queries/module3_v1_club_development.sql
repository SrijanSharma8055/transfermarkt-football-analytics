-- ============================================================
-- MODULE 3 (v1): Club Development Index — All Clubs
-- Question: Which clubs grow player market value the most
--           during a player's tenure?
-- Techniques: FIRST_VALUE() OVER, DISTINCT, HAVING COUNT(DISTINCT)
-- Note: v1 includes youth/reserve teams which distort results
--       due to near-zero entry valuations. See v2 for corrected
--       senior-clubs-only version.
-- ============================================================

USE transfermarkt;

WITH player_club_valuations AS (
    SELECT
        pv.player_id,
        pv.current_club_id,
        pv.current_club_name,
        FIRST_VALUE(pv.market_value_in_eur) OVER (
            PARTITION BY pv.player_id, pv.current_club_id
            ORDER BY pv.date ASC
        ) AS entry_value,
        FIRST_VALUE(pv.market_value_in_eur) OVER (
            PARTITION BY pv.player_id, pv.current_club_id
            ORDER BY pv.date DESC
        ) AS exit_value
    FROM player_valuations pv
    WHERE pv.market_value_in_eur > 0
      AND pv.current_club_name != 'Unknown'
),
player_club_growth AS (
    SELECT DISTINCT
        player_id,
        current_club_id,
        current_club_name,
        entry_value,
        exit_value,
        ROUND((exit_value - entry_value) / NULLIF(entry_value, 0) * 100, 1) AS pct_growth
    FROM player_club_valuations
    WHERE entry_value > 0
      AND exit_value > entry_value
),
club_development AS (
    SELECT
        current_club_name                           AS club,
        COUNT(DISTINCT player_id)                   AS players_developed,
        ROUND(AVG(pct_growth), 1)                   AS avg_value_growth_pct,
        ROUND(MAX(pct_growth), 1)                   AS best_development_pct,
        ROUND(AVG(exit_value) / 1000000, 2)         AS avg_exit_value_millions
    FROM player_club_growth
    GROUP BY current_club_name
    HAVING COUNT(DISTINCT player_id) >= 5
)
SELECT *,
    RANK() OVER (ORDER BY avg_value_growth_pct DESC) AS development_rank
FROM club_development
ORDER BY avg_value_growth_pct DESC
LIMIT 25;
