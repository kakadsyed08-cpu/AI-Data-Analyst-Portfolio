/*
===============================================================================
Project: Austin Bikeshare Operational & Rider Analytics
File: week4_day4_phase1_capstone_scorecard.sql
Author: Syed Abdul Kadir
Dataset: bigquery-public-data.austin_bikeshare.bikeshare_trips
Business Question:
  Which start stations ranked in the top 3 for daily trip volume each day in
  early January 2023, and how did their daily volume compare against both the
  prior day (DoD change) and their 3-day rolling average?
===============================================================================
*/

-- Step 1: Aggregate daily trips per start station
WITH daily_station_activity AS (
  SELECT
    DATE(start_time) AS trip_date,
    start_station_name,
    COUNT(trip_id) AS daily_trips,
    ROUND(AVG(duration_minutes), 2) AS avg_duration_mins
  FROM `bigquery-public-data.austin_bikeshare.bikeshare_trips`
  WHERE start_time >= '2023-01-01'
    AND start_time < '2023-01-15'
    AND start_station_name IS NOT NULL
  GROUP BY 1, 2
),

-- Step 2: Layer temporal offset (LAG), rolling trend (AVG), and daily ranking (DENSE_RANK)
station_window_metrics AS (
  SELECT
    trip_date,
    start_station_name,
    daily_trips,
    avg_duration_mins,
    -- Day 2 skill: Previous day's trip count for the same station
    LAG(daily_trips) OVER (
      PARTITION BY start_station_name
      ORDER BY trip_date ASC
    ) AS prev_day_trips,
    -- Day 3 skill: 3-day rolling average per station
    ROUND(
      AVG(daily_trips) OVER (
        PARTITION BY start_station_name
        ORDER BY trip_date ASC
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
      ),
      2
    ) AS rolling_3d_avg_trips,
    -- Day 1 skill: Rank stations within each day by trip volume
    DENSE_RANK() OVER (
      PARTITION BY trip_date
      ORDER BY daily_trips DESC
    ) AS daily_volume_rank
  FROM daily_station_activity
)

-- Step 3: Filter to top 3 stations per day and compute Day-over-Day (DoD) delta
SELECT
  trip_date,
  daily_volume_rank,
  start_station_name,
  daily_trips,
  prev_day_trips,
  daily_trips - prev_day_trips AS dod_trip_change,
  rolling_3d_avg_trips,
  avg_duration_mins
FROM station_window_metrics
WHERE daily_volume_rank <= 3
ORDER BY trip_date ASC, daily_volume_rank ASC;