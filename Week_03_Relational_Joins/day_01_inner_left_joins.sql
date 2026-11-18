-- Challenge: Enrich trip data with station metadata using an INNER JOIN
SELECT 
    t.trip_id,
    t.start_time,
    t.start_station_name,
    s.property_type AS Station_Property_Type,
    s.status AS Station_Status,
    t.duration_minutes
FROM 
    `bigquery-public-data.austin_bikeshare.bikeshare_trips` AS t
INNER JOIN 
    `bigquery-public-data.austin_bikeshare.bikeshare_stations` AS s
    ON t.start_station_name = s.name
WHERE 
    t.start_station_name IS NOT NULL
    AND t.duration_minutes > 0
ORDER BY 
    t.duration_minutes DESC,
    t.trip_id ASC
LIMIT 10;

-- Title: Ghost Station Audit (Anti-Join Pattern)
-- Description: Identifies trips referencing missing station names using a LEFT JOIN and IS NULL filter.
SELECT 
    t.start_station_name AS Missing_Start_Station,
    COUNT(*) AS Total_Missing_Trips
FROM 
    `bigquery-public-data.austin_bikeshare.bikeshare_trips` AS t
LEFT JOIN 
    `bigquery-public-data.austin_bikeshare.bikeshare_stations` AS s
    ON t.start_station_name = s.name
WHERE 
    s.name IS NULL
GROUP BY 
    t.start_station_name
ORDER BY 
    Total_Missing_Trips DESC,
    Missing_Start_Station ASC
LIMIT 10;