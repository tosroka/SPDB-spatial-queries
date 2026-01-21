WITH merged_streets AS (
    SELECT 
        tags->'name' AS street_name,
        ST_LineMerge(ST_Collect(geom)) AS geom
    FROM ways
    WHERE tags ? 'highway' AND tags ? 'name'
    GROUP BY tags->'name'
),
individual_stretches AS (
    SELECT 
        street_name, 
        (ST_Dump(geom)).geom AS simple_geom
    FROM merged_streets
    WHERE ST_Length(geom::geography) > 10
)
SELECT
    row_number() OVER (),
    s.street_name,
    ST_Length(s.simple_geom::geography) AS length_m,
    COUNT(l.id) AS lamp_count,
    ROUND((COUNT(l.id) / NULLIF(ST_Length(s.simple_geom::geography), 0) * 100)::numeric, 2) AS lamps_per_100m,
    s.simple_geom AS geom
FROM individual_stretches s
LEFT JOIN nodes l ON 
    l.tags->'highway' = 'street_lamp' 
    AND ST_DWithin(s.simple_geom::geography, l.geom::geography, 10)
GROUP BY s.street_name, s.simple_geom
ORDER BY lamps_per_100m DESC
LIMIT 20;