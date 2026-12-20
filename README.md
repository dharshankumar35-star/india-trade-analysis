# India's Trade Partners: Opportunity and Risk

An analysis of India's merchandise exports and imports by country, from FY2019-20 to FY2024-25, built from official Ministry of Commerce data.

**Live dashboard:** https://dharshankumar35-star.github.io/india-trade-analysis/

## Business question

Which countries does India depend on most for exports and imports, where is trade growing or shrinking, and where is the risk concentrated?

## Key findings

1. **The trade deficit grew 76%.** It rose from $161.3bn (FY2019-20) to $283.5bn (FY2024-25). Imports grew 52% ($474.7bn to $721.2bn) while exports grew 40% ($313.4bn to $437.7bn).
2. **Exports have stalled.** They have stayed near $437bn for two years, while imports reached a record $721.2bn.
3. **China accounts for about 35% of the deficit.** In FY2024-25 India sold China $14.3bn and bought $113.4bn, a $99.2bn gap. That gap was $48.6bn in FY2019-20.
4. **Imports from Russia grew about nine times**, from $7.1bn to $63.8bn, and from the UAE by 110% (+$33.1bn).
5. **The US is India's largest export market** ($86.5bn, 19.9% of exports) and its largest surplus partner ($40.9bn).
6. **Reliance on a few partners is rising.** The top five import sources went from 38.3% to 43.9% of imports. Concentration across all partners is still low overall, so the risk sits with specific partners, mainly China and Russia, not with the whole portfolio.
7. **FY2020-21 was the low point.** Imports fell 16.9% and exports 6.9%, so the deficit shrank to $102.6bn before rebounding sharply in FY2021-22.

## Data

- **Source:** Ministry of Commerce and Industry, TradeStat (tradestat.commerce.gov.in), Export and Import country-wise reports.
- **Downloaded:** 19 Dec 2026. Values are in US$ million, for financial years (April to March).
- **Size:** 2,794 rows covering about 240 export and 227 import partners over 6 years.
- **Validation:** the sum of country rows matches the portal's published total for all 12 country-year combinations (differences under $0.1m, from rounding). See the `Checks` sheet in `india_trade_clean.xlsx`.

## Method

1. **Cleaning (Excel and Python):** combined 6 downloaded files into one tidy table, standardized country names for the main partners, and flagged two non-country rows ("Unspecified" and "Installations in international waters"), which are excluded from partner rankings.
2. **Analysis (MySQL):** window functions (`LAG`, `RANK`, `SUM() OVER (PARTITION BY ...)`) and conditional aggregation to measure growth, partner rankings, trade balances and concentration (top-5 share and the Herfindahl-Hirschman Index).
3. **Dashboard (HTML and JavaScript, Chart.js):** four interactive views with a year filter.

## Repository contents

| File | Description |
|---|---|
| `india_trade_clean.csv` / `.xlsx` | Cleaned combined dataset (the Excel version includes the Checks and Notes sheets) |
| `trade_analysis.sql` | All SQL queries used in the analysis |
| `index.html` | Interactive dashboard |

## How to reproduce

1. Create a MySQL 8+ database and load `india_trade_clean.csv` into a table named `india_trade`.
2. Run the queries in `trade_analysis.sql`.

## Limitations

- This covers **merchandise (goods) trade only**, not services.
- The data shows **what changed, not why**. Causes such as energy prices or the pandemic's effect on 2020-21 are not tested here, so any explanation would need an outside source.
- Country-level values are as reported by the portal, which sometimes adds, renames or drops small territories between years.
- Data for recent years may be revised by the Ministry of Commerce.
