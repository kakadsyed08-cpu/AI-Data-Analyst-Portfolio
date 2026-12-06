SELECT
  start_station_name,
  trip_id,
  start_time,
  duration_minutes,
  LAG(duration_minutes) OVER (
    PARTITION BY start_station_name
    ORDER BY start_time ASC, trip_id ASC
  ) AS prev_duration_minutes,
  LEAD(duration_minutes) OVER (
    PARTITION BY start_station_name
    ORDER BY start_time ASC, trip_id ASC
  ) AS next_duration_minutes
FROM
  `bigquery-public-data.austin_bikeshare.bikeshare_trips`
WHERE
  start_station_name IS NOT NULL
  AND start_time IS NOT NULL
  AND duration_minutes IS NOT NULL
ORDER BY
  start_station_name ASC,
  start_time ASC,
  trip_id ASC
LIMIT 15;