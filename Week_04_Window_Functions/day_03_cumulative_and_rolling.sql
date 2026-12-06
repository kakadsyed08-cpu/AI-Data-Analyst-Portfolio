/*
===============================================================================
Project: Austin Bikeshare Operational & Rider Analytics
File: 01_cumulative_subscriber_growth.sql
Author: Syed Abdul Kadir
Dataset: bigquery-public-data.austin_bikeshare.bikeshare_trips
Business Question:
  How does cumulative daily trip volume build across each subscriber_type
  during the first 10 days of January 2023?
===============================================================================
*/

WITH daily_trips AS (
  SELECT
    DATE(start_time) AS trip_date,
    subscriber_type,
    COUNT(trip_id) AS daily_trips
  FROM `bigquery-public-data.austin_bikeshare.bikeshare_trips`
  WHERE start_time >= '2023-01-01'
    AND start_time < '2023-01-11'
    AND subscriber_type IS NOT NULL
  GROUP BY 1, 2
)

SELECT
  trip_date,
  subscriber_type,
  daily_trips,
  SUM(daily_trips) OVER (
    PARTITION BY subscriber_type
    ORDER BY trip_date ASC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_trips
FROM daily_trips
ORDER BY subscriber_type, trip_date;



/*
===============================================================================
Project: Austin Bikeshare Operational & Rider Analytics
File: 02_rolling_7d_avg_subscriber_trips.sql
Author: Syed Abdul Kadir
Dataset: bigquery-public-data.austin_bikeshare.bikeshare_trips
Business Question:
  How do cumulative trips and the 7-day rolling average of daily trips trend
  across each subscriber_type in January 2023?
===============================================================================
*/

WITH daily_trips AS (
  SELECT
    DATE(start_time) AS trip_date,
    subscriber_type,
    COUNT(trip_id) AS daily_trips
  FROM `bigquery-public-data.austin_bikeshare.bikeshare_trips`
  WHERE start_time >= '2023-01-01'
    AND start_time < '2023-02-01'
    AND subscriber_type IS NOT NULL
  GROUP BY 1, 2
)

SELECT
  trip_date,
  subscriber_type,
  daily_trips,
  SUM(daily_trips) OVER (
    PARTITION BY subscriber_type
    ORDER BY trip_date ASC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_trips,
  ROUND(
    AVG(daily_trips) OVER (
      PARTITION BY subscriber_type
      ORDER BY trip_date ASC
      ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ),
    2
  ) AS rolling_7d_avg_trips
FROM daily_trips
ORDER BY subscriber_type, trip_date;


/*
===============================================================================
Project: Austin Bikeshare Operational & Rider Analytics
File: 03_daily_share_of_cumulative_trips.sql
Author: Syed Abdul Kadir
Dataset: bigquery-public-data.austin_bikeshare.bikeshare_trips
Business Question:
  For each subscriber_type in January 2023, what percentage of the running
  cumulative trip total up to that date comes from that single day's trips?
===============================================================================
*/

WITH daily_trips AS (
  SELECT
    DATE(start_time) AS trip_date,
    subscriber_type,
    COUNT(trip_id) AS daily_trips
  FROM `bigquery-public-data.austin_bikeshare.bikeshare_trips`
  WHERE start_time >= '2023-01-01'
    AND start_time < '2023-02-01'
    AND subscriber_type IS NOT NULL
  GROUP BY 1, 2
)

SELECT
  trip_date,
  subscriber_type,
  daily_trips,
  SUM(daily_trips) OVER (
    PARTITION BY subscriber_type
    ORDER BY trip_date ASC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_trips,
  ROUND(
    AVG(daily_trips) OVER (
      PARTITION BY subscriber_type
      ORDER BY trip_date ASC
      ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ),
    2
  ) AS rolling_7d_avg_trips,
  ROUND(
    100.0 * daily_trips / SUM(daily_trips) OVER (
      PARTITION BY subscriber_type
      ORDER BY trip_date ASC
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ),
    2
  ) AS pct_of_cumulative
FROM daily_trips
ORDER BY subscriber_type, trip_date;


/*
===============================================================================
Project: Austin Bikeshare Operational & Rider Analytics
File: 04_top_stations_cumulative_and_rolling.sql
Author: Syed Abdul Kadir
Dataset: bigquery-public-data.austin_bikeshare.bikeshare_trips
Business Question:
  For the top 3 busiest start stations in January 2023, how do daily trips,
  MTD cumulative trips, the 7-day rolling average, and daily share of the
  cumulative total trend over the month?
===============================================================================
*/

-- Step 1: Identify the top 3 start stations by total January 2023 trip volume
WITH top_stations AS (
  SELECT
    start_station_name
  FROM `bigquery-public-data.austin_bikeshare.bikeshare_trips`
  WHERE start_time >= '2023-01-01'
    AND start_time < '2023-02-01'
    AND start_station_name IS NOT NULL
  GROUP BY start_station_name
  ORDER BY COUNT(trip_id) DESC
  LIMIT 3
),

-- Step 2: Aggregate daily trip counts strictly for those top 3 stations
daily_station_trips AS (
  SELECT
    DATE(t.start_time) AS trip_date,
    t.start_station_name,
    COUNT(t.trip_id) AS daily_trips
  FROM `bigquery-public-data.austin_bikeshare.bikeshare_trips` AS t
  INNER JOIN top_stations AS s
    ON t.start_station_name = s.start_station_name
  WHERE t.start_time >= '2023-01-01'
    AND t.start_time < '2023-02-01'
  GROUP BY 1, 2
)

-- Step 3: Compute cumulative, rolling, and share metrics per station
SELECT
  trip_date,
  start_station_name,
  daily_trips,
  SUM(daily_trips) OVER (
    PARTITION BY start_station_name
    ORDER BY trip_date ASC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS mtd_cumulative_trips,
  ROUND(
    AVG(daily_trips) OVER (
      PARTITION BY start_station_name
      ORDER BY trip_date ASC
      ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ),
    2
  ) AS rolling_7d_avg_trips,
  ROUND(
    100.0 * daily_trips / SUM(daily_trips) OVER (
      PARTITION BY start_station_name
      ORDER BY trip_date ASC
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ),
    2
  ) AS pct_of_mtd_cumulative
FROM daily_station_trips
ORDER BY start_station_name, trip_date;