-- ============================================================
-- MODULE 2: Age vs Peak Market Value by Position
-- Question: At what age do players hit peak market value,
--           and how does peak value differ by position?
-- Techniques: RANK() OVER PARTITION BY, TIMESTAMPDIFF, JOIN
-- Note: Correlated subquery approach replaced with window
--       function (RANK) to avoid timeout on 500k+ row table
-- ============================================================

USE transfermarkt;

WITH valued_players AS (
    SELECT
        pv.player_id,
        pv.market_value_in_eur,
        pv.date,
        p.position,
        TIMESTAMPDIFF(YEAR, p.date_of_birth, pv.date) AS age_at_valuation
    FROM player_valuations pv
    JOIN players p ON pv.player_id = p.player_id
    WHERE p.date_of_birth IS NOT NULL
      AND p.position IS NOT NULL
      AND pv.market_value_in_eur > 0
      AND TIMESTAMPDIFF(YEAR, p.date_of_birth, pv.date) BETWEEN 16 AND 38
),
ranked_valuations AS (
    SELECT *,
        RANK() OVER (PARTITION BY player_id ORDER BY market_value_in_eur DESC) AS value_rank
    FROM valued_players
),
peak_per_player AS (
    SELECT
        player_id,
        position,
        market_value_in_eur AS peak_value,
        age_at_valuation    AS age_at_peak
    FROM ranked_valuations
    WHERE value_rank = 1
)
SELECT
    position,
    ROUND(AVG(age_at_peak), 1)          AS avg_peak_age,
    ROUND(AVG(peak_value) / 1000000, 2) AS avg_peak_value_millions,
    COUNT(*)                            AS players_sampled,
    MIN(age_at_peak)                    AS earliest_peak,
    MAX(age_at_peak)                    AS latest_peak
FROM peak_per_player
GROUP BY position
ORDER BY avg_peak_age ASC;
