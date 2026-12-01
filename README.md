# SQL practice: electricity generation across 20 countries

Ten SQL queries (DuckDB) answering questions about electricity generation, coal dependence and wind and solar growth in 20 countries from 2000 to 2025, with a focus on South Africa.

**Tools:** SQL (DuckDB), Python, pandas

## What the queries demonstrate
| Query | Question | SQL concepts |
|---|---|---|
| Q1 | How much did each source generate in South Africa in 2025? | `UNION ALL`, `ORDER BY` |
| Q2 | Which five countries had the highest coal share in 2025? | calculated columns, `LIMIT` |
| Q3 | What was the average coal share by region? | `JOIN`, `GROUP BY`, `AVG` |
| Q4 | Which countries get more than 20% of electricity from wind and solar? | filtering on a calculation |
| Q5 | How did South Africa's coal share change year on year? | CTE, `LAG` window function |
| Q6 | How does each country rank on wind and solar within its region? | `RANK() OVER (PARTITION BY ...)` |
| Q7 | What is South Africa's five-year rolling average of generation per person? | moving-average window frame |
| Q8 | Which countries cut their coal share the most since 2000? | CTEs, self-join |
| Q9 | What is South Africa's cumulative solar generation? | running total with `SUM() OVER` |
| Q10 | Which countries have no 2025 data? | `LEFT JOIN` anti-join (data quality check) |

## Sample results (2025)
- **Highest coal share (Q2):** South Africa 81.4%, India 70.8%, Morocco 61.5%, China 54.3%, Poland 50.4%.
- **Average coal share by region (Q3):** Asia-Pacific 50.0%, Middle East 34.3%, Africa 28.6%, Europe 17.9%, Americas 6.4%.
- **Biggest coal share cuts since 2000 (Q8):** Poland (-44.5 points), Australia (-40.4), United States (-35.4).
- **Data quality (Q10):** Indonesia and Saudi Arabia have no 2025 row in the source data.

## Files
```
queries.sql                 the ten queries, each with its question
run_queries.py              loads the data into DuckDB and runs every query
data/electricity_data.csv   generation by country and year (TWh)
data/regions.csv            country to region lookup used for the joins
```

## Run it
Requires Python 3.10 or newer.
```
pip install -r requirements.txt
python run_queries.py
```

## Notes
- Electricity is in terawatt-hours (TWh). The "other" source combines oil, biofuel and other renewables.
- The regions lookup is a simple grouping made for this project (Africa, Americas, Asia-Pacific, Europe, Middle East).
- In Q7 the first four years use fewer than five values, so their averages cover a shorter window.

## Data source
Our World in Data energy dataset: https://github.com/owid/energy-data. It compiles data from Ember, the Energy Institute and other sources. Credit Our World in Data if you reuse the data, and check the source repository for its current licence terms.

## How this was built
Developed with AI assistance. The author ran the queries, checked the results and is responsible for the analysis.
