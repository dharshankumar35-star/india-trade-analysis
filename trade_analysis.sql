-- India Trade Partners: Opportunity and Risk (FY2019-20 to FY2024-25)
-- Source: Ministry of Commerce, TradeStat. Values in US$ million. MySQL 8+.
USE trade_project;

-- Q1a. Yearly exports, imports and trade deficit (US$ bn)
SELECT financial_year,
       ROUND(SUM(CASE WHEN direction='Export' THEN value_usd_million END)/1000,1) AS exports_bn,
       ROUND(SUM(CASE WHEN direction='Import' THEN value_usd_million END)/1000,1) AS imports_bn,
       ROUND((SUM(CASE WHEN direction='Import' THEN value_usd_million END)
            - SUM(CASE WHEN direction='Export' THEN value_usd_million END))/1000,1) AS trade_deficit_bn
FROM india_trade GROUP BY financial_year ORDER BY financial_year;

-- Q1b. Year-on-year growth
WITH yearly AS (
  SELECT financial_year,
         SUM(CASE WHEN direction='Export' THEN value_usd_million END) AS exports,
         SUM(CASE WHEN direction='Import' THEN value_usd_million END) AS imports
  FROM india_trade GROUP BY financial_year)
SELECT financial_year,
  ROUND((exports-LAG(exports) OVER (ORDER BY financial_year))*100/LAG(exports) OVER (ORDER BY financial_year),1) AS export_growth_pct,
  ROUND((imports-LAG(imports) OVER (ORDER BY financial_year))*100/LAG(imports) OVER (ORDER BY financial_year),1) AS import_growth_pct
FROM yearly ORDER BY financial_year;

-- Q2a. Top 10 export destinations, 2024-25 (change 'Export' to 'Import' for import sources)
SELECT country_clean, ROUND(value_usd_million/1000,1) AS exports_bn,
       ROUND(value_usd_million*100/SUM(value_usd_million) OVER (),1) AS share_pct
FROM india_trade
WHERE direction='Export' AND financial_year='2024-2025'
  AND country NOT IN ('UNSPECIFIED','INSTALLATIONS IN INTERNATIONAL WATERS')
ORDER BY value_usd_million DESC LIMIT 10;

-- Q2b. Top-5 partner share by year
WITH ranked AS (
  SELECT direction, financial_year, value_usd_million,
         RANK() OVER (PARTITION BY direction, financial_year ORDER BY value_usd_million DESC) AS rnk,
         SUM(value_usd_million) OVER (PARTITION BY direction, financial_year) AS total
  FROM india_trade
  WHERE country NOT IN ('UNSPECIFIED','INSTALLATIONS IN INTERNATIONAL WATERS'))
SELECT direction, financial_year,
       ROUND(SUM(CASE WHEN rnk<=5 THEN value_usd_million END)*100/MAX(total),1) AS top5_share_pct
FROM ranked GROUP BY direction, financial_year ORDER BY direction, financial_year;

-- Q3. Biggest gainers by partner, 2019-20 vs 2024-25 (partners >= $1bn at start)
-- Change 'Import' to 'Export' and DESC to ASC for the other three views
WITH t AS (
  SELECT direction, country_clean,
         SUM(CASE WHEN financial_year='2019-2020' THEN value_usd_million END) AS v_start,
         SUM(CASE WHEN financial_year='2024-2025' THEN value_usd_million END) AS v_end
  FROM india_trade
  WHERE country NOT IN ('UNSPECIFIED','INSTALLATIONS IN INTERNATIONAL WATERS')
  GROUP BY direction, country_clean)
SELECT country_clean, ROUND(v_start/1000,1) AS start_bn, ROUND(v_end/1000,1) AS end_bn,
       ROUND((v_end-v_start)/1000,1) AS change_bn, ROUND((v_end-v_start)*100/v_start,1) AS growth_pct
FROM t WHERE direction='Import' AND v_start>=1000 ORDER BY change_bn DESC LIMIT 10;

-- Q4. Trade balance by partner, 2024-25 (DESC = top surpluses, ASC = top deficits)
SELECT country_clean,
       ROUND(SUM(CASE WHEN direction='Export' THEN value_usd_million ELSE 0 END)/1000,1) AS exports_bn,
       ROUND(SUM(CASE WHEN direction='Import' THEN value_usd_million ELSE 0 END)/1000,1) AS imports_bn,
       ROUND((SUM(CASE WHEN direction='Export' THEN value_usd_million ELSE 0 END)
            - SUM(CASE WHEN direction='Import' THEN value_usd_million ELSE 0 END))/1000,1) AS balance_bn
FROM india_trade
WHERE financial_year='2024-2025'
  AND country NOT IN ('UNSPECIFIED','INSTALLATIONS IN INTERNATIONAL WATERS')
GROUP BY country_clean ORDER BY balance_bn ASC LIMIT 10;

-- Q5a. Share of imports from key partners by year
WITH tot AS (
  SELECT financial_year, SUM(value_usd_million) AS total FROM india_trade
  WHERE direction='Import' AND country NOT IN ('UNSPECIFIED','INSTALLATIONS IN INTERNATIONAL WATERS')
  GROUP BY financial_year)
SELECT i.financial_year,
  ROUND(SUM(CASE WHEN country_clean='China' THEN value_usd_million END)*100/MAX(total),1) AS china_pct,
  ROUND(SUM(CASE WHEN country_clean='Russia' THEN value_usd_million END)*100/MAX(total),1) AS russia_pct,
  ROUND(SUM(CASE WHEN country_clean='United Arab Emirates' THEN value_usd_million END)*100/MAX(total),1) AS uae_pct
FROM india_trade i JOIN tot USING (financial_year)
WHERE direction='Import' AND country NOT IN ('UNSPECIFIED','INSTALLATIONS IN INTERNATIONAL WATERS')
GROUP BY i.financial_year ORDER BY i.financial_year;

-- Q5b. Herfindahl-Hirschman Index (0-10,000) of partner concentration by year
WITH s AS (
  SELECT direction, financial_year,
         value_usd_million*100/SUM(value_usd_million) OVER (PARTITION BY direction, financial_year) AS sh
  FROM india_trade
  WHERE country NOT IN ('UNSPECIFIED','INSTALLATIONS IN INTERNATIONAL WATERS'))
SELECT direction, financial_year, ROUND(SUM(sh*sh),0) AS hhi
FROM s GROUP BY direction, financial_year ORDER BY direction, financial_year;
