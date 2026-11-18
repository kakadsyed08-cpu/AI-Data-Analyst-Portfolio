-- =====================================================================
-- Module: Week 3 - Relational Joins & Dimensional Enrichment (Day 3)
-- Objective: Pre-aggregate trip departures and enrich with station 
--            metadata (property_type) using a CTE and INNER JOIN.
-- Dataset: bigquery-public-data.austin_bikeshare
-- =====================================================================

WITH station_activity AS (
    -- Step 1: Pre-aggregate high-volume fact table to prevent row duplication
    SELECT 
        start_station_name,
        COUNT(trip_id) AS total_departures
    FROM 
        `bigquery-public-data.austin_bikeshare.bikeshare_trips`
    WHERE 
        start_station_name IS NOT NULL
    GROUP BY 
        start_station_name
)
-- Step 2: Join pre-aggregated metrics to the static dimension table
SELECT
      sa.start_station_name,
      sa.total_departures,
      s.property_type
FROM
      station_activity AS sa
INNER JOIN
      `bigquery-public-data.austin_bikeshare.bikeshare_stations` AS s
ON 
      sa.start_station_name = s.name
ORDER BY
      sa.total_departures DESC,
      sa.start_station_name ASC
LIMIT 15;