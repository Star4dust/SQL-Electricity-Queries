-- Electricity generation: 10 SQL queries (DuckDB)
-- Tables:  generation (country, iso_code, year, population, electricity_generation, coal_electricity,
--                      gas_electricity, nuclear_electricity, hydro_electricity, wind_electricity,
--                      solar_electricity, other_electricity)   -- electricity in TWh
--          regions    (country, region)

-- Q1: How much did each source generate in South Africa in 2025? (UNION ALL, ORDER BY)
SELECT 'Coal' AS source, coal_electricity AS twh FROM generation WHERE country = 'South Africa' AND year = 2025
UNION ALL
SELECT 'Nuclear', nuclear_electricity FROM generation WHERE country = 'South Africa' AND year = 2025
UNION ALL
SELECT 'Hydro', hydro_electricity FROM generation WHERE country = 'South Africa' AND year = 2025
UNION ALL
SELECT 'Wind', wind_electricity FROM generation WHERE country = 'South Africa' AND year = 2025
UNION ALL
SELECT 'Solar', solar_electricity FROM generation WHERE country = 'South Africa' AND year = 2025
UNION ALL
SELECT 'Other', other_electricity FROM generation WHERE country = 'South Africa' AND year = 2025
ORDER BY twh DESC;

-- Q2: Which five countries had the highest coal share in 2025? (calculated column, LIMIT)
SELECT country,
       ROUND(coal_electricity / electricity_generation * 100, 1) AS coal_share_pct
FROM generation
WHERE year = 2025
ORDER BY coal_share_pct DESC
LIMIT 5;

-- Q3: What was the average coal share by region in 2025? (JOIN, GROUP BY)
SELECT r.region,
       COUNT(*) AS countries,
       ROUND(AVG(g.coal_electricity / g.electricity_generation * 100), 1) AS avg_coal_share_pct
FROM generation AS g
JOIN regions AS r ON r.country = g.country
WHERE g.year = 2025
GROUP BY r.region
ORDER BY avg_coal_share_pct DESC;

-- Q4: Which countries got more than 20% of their electricity from wind and solar in 2025? (WHERE on a calculation)
SELECT country,
       ROUND((wind_electricity + solar_electricity) / electricity_generation * 100, 1) AS wind_solar_share_pct
FROM generation
WHERE year = 2025
  AND (wind_electricity + solar_electricity) / electricity_generation > 0.20
ORDER BY wind_solar_share_pct DESC;

-- Q5: How did South Africa's coal share change year on year? (CTE, LAG window function)
WITH sa AS (
    SELECT year, coal_electricity / electricity_generation * 100 AS coal_share
    FROM generation
    WHERE country = 'South Africa'
)
SELECT year,
       ROUND(coal_share, 1) AS coal_share_pct,
       ROUND(coal_share - LAG(coal_share) OVER (ORDER BY year), 1) AS change_pp
FROM sa
ORDER BY year;

-- Q6: How does each country rank on wind and solar share within its region in 2025? (RANK, PARTITION BY)
SELECT r.region,
       g.country,
       ROUND((g.wind_electricity + g.solar_electricity) / g.electricity_generation * 100, 1) AS wind_solar_share_pct,
       RANK() OVER (
           PARTITION BY r.region
           ORDER BY (g.wind_electricity + g.solar_electricity) / g.electricity_generation DESC
       ) AS rank_in_region
FROM generation AS g
JOIN regions AS r ON r.country = g.country
WHERE g.year = 2025
ORDER BY r.region, rank_in_region;

-- Q7: What was South Africa's five-year rolling average of electricity generated per person? (moving average window)
SELECT year,
       ROUND(electricity_generation * 1e9 / population, 0) AS kwh_per_person,
       ROUND(AVG(electricity_generation * 1e9 / population)
             OVER (ORDER BY year ROWS BETWEEN 4 PRECEDING AND CURRENT ROW), 0) AS rolling_5yr_avg
FROM generation
WHERE country = 'South Africa'
ORDER BY year;

-- Q8: Which countries cut their coal share the most between 2000 and 2025? (CTEs, self-join)
WITH coal_share AS (
    SELECT country, year, coal_electricity / electricity_generation * 100 AS share
    FROM generation
    WHERE year IN (2000, 2025)
)
SELECT a.country,
       ROUND(a.share, 1) AS coal_share_2000,
       ROUND(b.share, 1) AS coal_share_2025,
       ROUND(b.share - a.share, 1) AS change_pp
FROM coal_share AS a
JOIN coal_share AS b ON a.country = b.country AND a.year = 2000 AND b.year = 2025
ORDER BY change_pp ASC
LIMIT 5;

-- Q9: What is South Africa's cumulative solar generation by year? (running total with SUM OVER)
SELECT year,
       ROUND(solar_electricity, 2) AS solar_twh,
       ROUND(SUM(solar_electricity) OVER (ORDER BY year), 2) AS cumulative_solar_twh
FROM generation
WHERE country = 'South Africa' AND year >= 2010
ORDER BY year;

-- Q10: Data quality check: which countries have no 2025 row? (LEFT JOIN anti-join)
SELECT r.country
FROM regions AS r
LEFT JOIN generation AS g ON g.country = r.country AND g.year = 2025
WHERE g.country IS NULL;
