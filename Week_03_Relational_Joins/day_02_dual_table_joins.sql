-- Title: Dual-Table Join Route Report
-- Description: Joins bikeshare_trips with bikeshare_stations twice to evaluate start and end station property types simultaneously.
SELECT 
    t.trip_id, 
    t.duration_minutes,
    t.start_station_name,
    s_start.property_type AS start_property_type,
    t.end_station_name,
    s_end.property_type AS end_property_type
FROM
    `bigquery-public-data.austin_bikeshare.bikeshare_trips` AS t
INNER JOIN
    `bigquery-public-data.austin_bikeshare.bikeshare_stations` AS s_start
    ON t.start_station_name = s_start.name
INNER JOIN
    `bigquery-public-data.austin_bikeshare.bikeshare_stations` AS s_end
    ON t.end_station_name = s_end.name
WHERE
    t.duration_minutes > 0
ORDER BY
    t.duration_minutes DESC,
    t.trip_id ASC
LIMIT 10;