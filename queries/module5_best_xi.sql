-- ============================================================
-- MODULE 5: All-Time Best Value XI
-- Question: Who is the highest-ever-valued player at each
--           sub-position, forming an all-time starting XI?
-- Techniques: MAX() aggregation, RANK() OVER PARTITION BY
-- Note: One row with blank sub_position (Wesley Sonck) is a
--       data quality artifact — excluded via WHERE sub_position
--       IS NOT NULL in player_peaks CTE.
-- ============================================================

USE transfermarkt;

WITH player_peaks AS (
    SELECT
        pv.player_id,
        p.name,
        p.sub_position,
        p.current_club_name,
        MAX(pv.market_value_in_eur) AS peak_value
    FROM player_valuations pv
    JOIN players p ON pv.player_id = p.player_id
    WHERE p.sub_position IS NOT NULL
      AND p.sub_position != ''
    GROUP BY pv.player_id, p.name, p.sub_position, p.current_club_name
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY sub_position ORDER BY peak_value DESC) AS pos_rank
    FROM player_peaks
)
SELECT
    sub_position,
    name,
    current_club_name,
    ROUND(peak_value / 1000000, 1) AS peak_value_millions
FROM ranked
WHERE pos_rank = 1
ORDER BY peak_value_millions DESC;
