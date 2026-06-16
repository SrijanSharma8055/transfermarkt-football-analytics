# Football Market Value & Transfer Analytics (SQL)

A MySQL-based analytics project exploring player valuations, transfer efficiency, age-value curves, club development, career trajectories, and an all-time "Best Value XI" — built on the [Transfermarkt dataset by David Cariboo](https://www.kaggle.com/datasets/davidcariboo/player-scores).

## 1. Project Overview

**Business question:** How do market value, age, transfer fees, and club development interact across a player's career — and what do clubs' transfer decisions reveal about spending efficiency?

This project was built independently — dataset selection, schema design, data cleaning, and all analytical questions were defined from scratch (not from a tutorial). Five analysis modules were designed, each demonstrating a different core SQL skill: CTEs, window functions (`RANK`, `LAG`, `FIRST_VALUE`), conditional aggregation, and multi-table joins.

## 2. Dataset

- **Source:** Transfermarkt data via Kaggle (`davidcariboo/player-scores`), scraped from transfermarkt.com, updated weekly.
- **Tables used:**

| Table | Rows | Purpose |
|---|---|---|
| `players` | 47,701 | Player bio data, position, valuations |
| `clubs` | 796 | Club-level metadata |
| `competitions` | 69 | League/competition reference |
| `transfers` | 40,208 | Transfer records (fee, market value, dates) |
| `player_valuations` | 507,815 | Time-series market value per player (2000–2026) |
| `appearances` | 1,885,688 | Match-level appearance stats |

## 3. Setup

- **Database:** MySQL 8.0+ (required for window function support)
- **Import method:** Large CSVs (`appearances`, `players`, `player_valuations`) were loaded via `LOAD DATA LOCAL INFILE` from the MySQL command line — the GUI import wizard fails silently/times out on files over ~100MB.
- Schema (`CREATE TABLE` statements) included in `/schema/schema.sql`.

## 4. Data Limitations (acknowledged upfront)

Being transparent about data quality is part of the analysis, not a weakness:

- **`appearances` table:** ~66% of 2024/25 season records are missing across all competitions — a known gap in the source dataset. Doesn't affect this project's modules (none rely on appearances), but worth noting if extended.
- **Transfer fee data:** Reliable fee data is concentrated in 2012–2025 (200+ records/year). Pre-2012 fee data is sparse and excluded from Module 1.
- **Club Development Index (Module 3):** Youth/reserve team rows (U19, U21, B-teams) produce extreme percentage growth figures (entry values near €0) and were noted separately from senior-club results.
- **Player position data:** A small number of records have missing `sub_position` (~174 players), grouped as "Missing" in Module 2 and excluded from Module 5's final XI.

## 5. Analysis Modules

### Module 1 — Transfer Efficiency: Are Clubs Smart Buyers?
**Question:** For transfers with both a fee and a market value (2012–2025), which clubs overpay or underpay relative to assessed value?

**Techniques:** CTEs, `NULLIF`, conditional filtering, `RANK() OVER`, aggregation with `HAVING`.

**Key findings:**
- Premier League clubs (Man Utd, Chelsea, Arsenal) pay the largest premiums — 3x to 13x market value on average — reflecting brand/league premium pricing.
- The best-value buyers are mid-table clubs in Russia, Turkey, and Eastern Europe (e.g., Fakel Voronezh at 0.17x), who consistently acquire players the market has undervalued — sorry, *overvalued downward* relative to what they pay.
- **Notable nuance:** Man Utd's *ratio* (12.8x) looks extreme, but their *total absolute overpay* is actually negative (-€17.7M) — a good talking point on why ratio and absolute metrics tell different stories.

### Module 2 — Age vs Peak Value by Position
**Question:** At what age do players hit their peak market value, and how does peak value differ by position?

**Techniques:** Window functions (`RANK() OVER PARTITION BY`), `TIMESTAMPDIFF`, aggregation.

**Key findings:**
- Peak age is remarkably consistent across positions (23.3–23.8 years) — challenges the common assumption that defenders peak meaningfully later than attackers.
- Attackers command the highest average peak value (€4.63M) — nearly 3x goalkeepers (€1.67M).
- Sample sizes: 16,159 attackers vs. 8,217 goalkeepers sampled, reflecting positional market depth.

### Module 3 — Club Development Index
**Question:** Which clubs develop the most player value during a player's time there?

**Techniques:** `FIRST_VALUE() OVER`, percentage-growth calculation, `HAVING COUNT(DISTINCT ...)`.

**v1 finding (initial pass):** Youth academy teams (FC Luzern U21, PSV Eindhoven U19) showed extreme percentage growth (20,000%+) due to near-zero entry valuations — identified as a data artifact rather than a meaningful development signal.

**v2 — corrected for senior clubs only:**
A second pass excludes youth/reserve/academy clubs via name-pattern filtering (`NOT REGEXP 'U1[7-9]|U2[0-3]|II|B$|Youth|Reserve|Academy|Sub-[0-9]'`) and sets a €100k entry-value floor to remove near-zero noise.

**Key findings (v2):**
- **Real Madrid** posted the single best individual development (109,900% — one player went from a €100k entry valuation to peak value), with 65 players developed and €26.18M avg exit value.
- **PSG** (99 players, €22.47M avg exit), **Manchester City** (74 players, €25.82M avg exit), **Liverpool** (78 players, €20.27M avg exit), and **Chelsea** (105 players, €20.93M avg exit) all rank in the top 25 — consistent with their reputations as elite development pipelines.
- **RB Leipzig** ranks #11 (85 players, €17.54M avg exit) — notable because Leipzig's entire transfer strategy is publicly built around buying undervalued young talent and developing it. The data independently confirms this without requiring prior football knowledge — a good "data validates known reality" talking point.
- Caveat: name-pattern filtering is a heuristic, not a verified team-type flag — a small number of senior clubs with "B" in their name could theoretically be misclassified.

### Module 4 — Player Value Trajectory
**Question:** How does a player's market value evolve year-on-year across their career, and where are they relative to their career peak?

**Techniques:** `LAG() OVER`, `MAX() OVER` (career peak), percent-of-peak calculation.

**Key findings:**
- **Cristiano Ronaldo:** Peaked at €116.67M (2015, age 30) → down to 12.9% of peak by 2023 (age 38) — a clean, near-linear decline curve.
- **Kylian Mbappé:** Reached 100% of peak (€200M) at age 20 (2019) — the youngest peak among the five elite players analyzed — and remains at 90% in 2024.
- **Erling Haaland:** At 98.3% of career peak at age 25 (2025), suggesting he may not have peaked yet within the data window.

### Module 5 — Best Value XI (All-Time)
**Question:** Who is the single highest-ever-valued player at each position, forming an all-time "Best Value XI"?

**Techniques:** `MAX()` aggregation, `RANK() OVER PARTITION BY sub_position`.

**Result (peak market value, €m):**

| Position | Player | Peak Value (€m) |
|---|---|---|
| Centre-Forward | Kylian Mbappé / Erling Haaland | 200.0 |
| Attacking Mid / Winger | Neymar, Bellingham, Vinicius Jr, Messi | 180.0 |
| Second Striker | Antoine Griezmann | 150.0 |
| Central/Defensive Mid | Valverde, Rodri | 130.0 |
| Right-Back | Trent Alexander-Arnold | 110.0 |
| Centre-Back / GK | Van Dijk, Oblak | 100.0 |
| Left-Back | Robertson, Davies | 80.0 |

*(Full ranked output across all sub-positions in `/queries/module5_best_xi.sql`)*

## 6. Repository Structure

```
/schema/schema.sql          -- table definitions
/queries/module1_transfer_efficiency.sql
/queries/module2_age_value_curve.sql
/queries/module3_club_development.sql
/queries/module4_value_trajectory.sql
/queries/module5_best_xi.sql
/README.md
```

## 7. Tech Stack

- **MySQL 8.0** (window functions, CTEs)
- **MySQL command line** for large CSV imports (`LOAD DATA LOCAL INFILE`)
- Dataset: Kaggle (Transfermarkt via davidcariboo)

## 8. Possible Extensions

- Add visualizations (Python/matplotlib or Tableau) for Module 4's career trajectories.
- Extend Module 3 by filtering out youth/reserve teams for a cleaner senior-club comparison.
- Join `appearances` data to correlate playing time with value growth (Module 6 candidate).
