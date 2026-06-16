-- ============================================================
-- MODULE 4: Player Value Trajectory
-- Question: How does market value evolve year-on-year across
--           a player's career, and where are they vs their peak?
-- Techniques: LAG() OVER, MAX() OVER (career peak),
--             TIMESTAMPDIFF, NULLIF, multi-level CTEs
-- Note: GROUP BY excludes age to avoid duplicate rows when a
--       player's birthday falls between two valuation dates in
--       the same calendar year. Age derived from MAX(date)
--       within the year instead.
-- ============================================================

USE transfermarkt;

WITH annual_value AS (
    SELECT
        pv.player_id,
        p.name,
        p.position,
        YEAR(pv.date)                                               AS yr,
        TIMESTAMPDIFF(YEAR, p.date_of_birth, MAX(pv.date))         AS age,
        ROUND(AVG(pv.market_value_in_eur) / 1000000, 2)            AS avg_value_millions
    FROM player_valuations pv
    JOIN players p ON pv.player_id = p.player_id
    WHERE p.date_of_birth IS NOT NULL
      AND pv.market_value_in_eur > 0
    GROUP BY pv.player_id, p.name, p.position, yr
),
trajectory AS (
    SELECT *,
        LAG(avg_value_millions) OVER (
            PARTITION BY player_id ORDER BY yr
        )                                                           AS prev_year_value,
        ROUND(avg_value_millions - LAG(avg_value_millions) OVER (
            PARTITION BY player_id ORDER BY yr
        ), 2)                                                       AS yoy_change_millions,
        MAX(avg_value_millions) OVER (
            PARTITION BY player_id
        )                                                           AS career_peak_millions
    FROM annual_value
)
SELECT
    name,
    position,
    yr,
    age,
    avg_value_millions,
    prev_year_value,
    yoy_change_millions,
    career_peak_millions,
    ROUND(avg_value_millions / NULLIF(career_peak_millions, 0) * 100, 1) AS pct_of_peak
FROM trajectory
WHERE name IN (
    'Lionel Messi',
    'Cristiano Ronaldo',
    'Neymar',
    'Kylian Mbappé',
    'Erling Haaland'
)
ORDER BY name, yr;
