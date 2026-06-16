-- ============================================================
-- MODULE 1: Transfer Efficiency Analysis
-- Question: Which clubs overpay or underpay relative to a
--           player's assessed market value at time of transfer?
-- Scope: 2012–2025, transfers with known fees only
-- Techniques: CTEs, NULLIF, RANK() OVER, conditional filtering
-- ============================================================

USE transfermarkt;

-- PART A: Worst value buyers (highest fee-to-value ratio)
WITH transfer_efficiency AS (
    SELECT
        t.player_name,
        t.from_club_name,
        t.to_club_name,
        t.transfer_date,
        YEAR(t.transfer_date)                                           AS transfer_year,
        t.transfer_fee,
        t.market_value_in_eur,
        ROUND(t.transfer_fee / NULLIF(t.market_value_in_eur, 0), 2)    AS fee_to_value_ratio,
        ROUND((t.transfer_fee - t.market_value_in_eur) / 1000000, 2)   AS overpay_millions
    FROM transfers t
    WHERE t.transfer_fee > 0
      AND t.market_value_in_eur > 0
      AND YEAR(t.transfer_date) BETWEEN 2012 AND 2025
),
club_efficiency AS (
    SELECT
        to_club_name                            AS buying_club,
        COUNT(*)                                AS transfers_made,
        ROUND(AVG(fee_to_value_ratio), 2)       AS avg_fee_to_value_ratio,
        ROUND(SUM(overpay_millions), 1)         AS total_overpay_millions,
        ROUND(AVG(overpay_millions), 2)         AS avg_overpay_per_transfer
    FROM transfer_efficiency
    GROUP BY to_club_name
    HAVING COUNT(*) >= 3
)
SELECT *,
    RANK() OVER (ORDER BY avg_fee_to_value_ratio DESC)  AS overpay_rank,
    RANK() OVER (ORDER BY avg_fee_to_value_ratio ASC)   AS value_rank
FROM club_efficiency
ORDER BY avg_fee_to_value_ratio DESC
LIMIT 30;


-- PART B: Best value buyers (lowest fee-to-value ratio)
WITH transfer_efficiency AS (
    SELECT
        t.to_club_name                                                  AS buying_club,
        t.player_name,
        t.transfer_fee,
        t.market_value_in_eur,
        ROUND(t.transfer_fee / NULLIF(t.market_value_in_eur, 0), 2)    AS fee_to_value_ratio,
        ROUND((t.transfer_fee - t.market_value_in_eur) / 1000000, 2)   AS overpay_millions
    FROM transfers t
    WHERE t.transfer_fee > 0
      AND t.market_value_in_eur > 0
      AND YEAR(t.transfer_date) BETWEEN 2012 AND 2025
),
club_efficiency AS (
    SELECT
        buying_club,
        COUNT(*)                                AS transfers_made,
        ROUND(AVG(fee_to_value_ratio), 2)       AS avg_fee_to_value_ratio,
        ROUND(SUM(overpay_millions), 1)         AS total_overpay_millions
    FROM transfer_efficiency
    GROUP BY buying_club
    HAVING COUNT(*) >= 3
)
SELECT *
FROM club_efficiency
ORDER BY avg_fee_to_value_ratio ASC
LIMIT 20;
