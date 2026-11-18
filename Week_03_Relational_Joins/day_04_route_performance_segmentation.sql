-- =====================================================================
-- Module: Week 3 - Relational Joins & Dimensional Enrichment (Day 4 Capstone)
-- Objective: Multi-stage CTE pipeline with dual dimension joins & case tiering
-- Dataset: bigquery-public-data.austin_bikeshare
-- =====================================================================

WITH route_summary AS (
    SELECT 
        start_station_name,
        end_station_name,
        COUNT(trip_id) AS route_trip_count,
        ROUND(AVG(duration_minutes), 2) AS avg_duration_minutes
    FROM 
        `bigquery-public-data.austin_bikeshare.bikeshare_trips`
    WHERE 
        start_station_name IS NOT NULL
        AND end_station_name IS NOT NULL
    GROUP BY 
        start_station_name,
        end_station_name
)
SELECT 
    rs.start_station_name,
    start_s.property_type AS start_property_type,
    rs.end_station_name,
    end_s.property_type AS end_property_type,
    rs.route_trip_count,
    rs.avg_duration_minutes,
    CASE 
        WHEN rs.route_trip_count >= 500 THEN 'Tier 1: High-Volume Corridor'
        WHEN rs.route_trip_count BETWEEN 100 AND 499 THEN 'Tier 2: Moderate Commuter Route'
        WHEN rs.route_trip_count BETWEEN 20 AND 99 THEN 'Tier 3: Standard Route'
        ELSE 'Tier 4: Low-Volume / Niche Route'
    END AS route_performance_tier
FROM 
    route_summary AS rs
INNER JOIN 
    `bigquery-public-data.austin_bikeshare.bikeshare_stations` AS start_s
    ON rs.start_station_name = start_s.name
INNER JOIN 
    `bigquery-public-data.austin_bikeshare.bikeshare_stations` AS end_s
    ON rs.end_station_name = end_s.name
ORDER BY 
    rs.route_trip_count DESC,
    rs.start_station_name ASC
LIMIT 20;