-- Week 4, Day 1: Ranking & Partitioning
-- Goal: Find the top 3 longest trips per starting station and compare ROW_NUMBER, RANK, and DENSE_RANK

WITH ranked_trips AS (
  SELECT
    start_station_name,
    trip_id,
    duration_minutes,
    ROW_NUMBER() OVER (
      PARTITION BY start_station_name
      ORDER BY duration_minutes DESC, trip_id ASC
    ) AS row_num,
    RANK() OVER (
      PARTITION BY start_station_name
      ORDER BY duration_minutes DESC
    ) AS trip_rank,
    DENSE_RANK() OVER (
      PARTITION BY start_station_name
      ORDER BY duration_minutes DESC
    ) AS dense_trip_rank
  FROM
    `bigquery-public-data.austin_bikeshare.bikeshare_trips`
  WHERE
    start_station_name IS NOT NULL
    AND duration_minutes IS NOT NULL
    AND duration_minutes > 0
)
SELECT
  start_station_name,
  trip_id,
  duration_minutes,
  row_num,
  trip_rank,
  dense_trip_rank
FROM
  ranked_trips
WHERE
  dense_trip_rank <= 3
ORDER BY
  start_station_name ASC,
  dense_trip_rank ASC,
  trip_id ASC;




-- Week 4, Day 1 (Shortcut): Top 3 longest trips per station using QUALIFY
SELECT
  start_station_name,
  trip_id,
  duration_minutes,
  ROW_NUMBER() OVER (
    PARTITION BY start_station_name
    ORDER BY duration_minutes DESC, trip_id ASC
  ) AS row_num,
  RANK() OVER (
    PARTITION BY start_station_name
    ORDER BY duration_minutes DESC
  ) AS trip_rank,
  DENSE_RANK() OVER (
    PARTITION BY start_station_name
    ORDER BY duration_minutes DESC
  ) AS dense_trip_rank
FROM
  `bigquery-public-data.austin_bikeshare.bikeshare_trips`
WHERE
  start_station_name IS NOT NULL
  AND duration_minutes IS NOT NULL
  AND duration_minutes > 0
QUALIFY
  dense_trip_rank <= 3
ORDER BY
  start_station_name ASC,
  dense_trip_rank ASC,
  trip_id ASC;



-- Identify the top 2 longest trips per subscriber_type and compare
              ROW_NUMBER(), RANK(), and DENSE_RANK() behavior on tied durations.

SELECT
  subscriber_type,
  trip_id,
  duration_minutes,

  -- Sequential unique row count within each subscriber tier (tie-broken by trip_id)
  ROW_NUMBER() OVER (
    PARTITION BY subscriber_type
    ORDER BY duration_minutes DESC, trip_id ASC
  ) AS row_num,

  -- Standard competition ranking (leaves gaps after ties, e.g., 1, 2, 2, 4)
  RANK() OVER (
    PARTITION BY subscriber_type
    ORDER BY duration_minutes DESC
  ) AS trip_rank,

  -- Dense ranking (no gaps after ties, e.g., 1, 2, 2, 3)
  DENSE_RANK() OVER (
    PARTITION BY subscriber_type
    ORDER BY duration_minutes DESC
  ) AS trip_dense_rank

FROM
  `bigquery-public-data.austin_bikeshare.bikeshare_trips`

-- Step 1: Data hygiene filter applied BEFORE window calculations
WHERE
  subscriber_type IS NOT NULL
  AND duration_minutes IS NOT NULL
  AND duration_minutes > 0

-- Step 2: Post-window filter keeping top 2 duration tiers per subscriber_type
QUALIFY
  trip_dense_rank <= 2

-- Step 3: Deterministic final presentation order
ORDER BY
  subscriber_type ASC,
  trip_dense_rank ASC,
  trip_id ASC;