WITH way_geoms AS (
    SELECT 
        w.id,
        w.tags,
        ST_MakeLine(n.geom ORDER BY array_position(w.nodes, n.id)) AS geom
    FROM ways w
    JOIN nodes n ON n.id = ANY(w.nodes)
    WHERE (w.tags ? 'highway' OR w.tags ? 'railway')
    GROUP BY w.id
),
raw_intersections AS (
    SELECT 
		-- obliczanie kąta przecięcia
		-- https://gis.stackexchange.com/questions/25126/how-to-calculate-the-angle-at-which-two-lines-intersect-in-postgis
        ST_Intersection(roads.geom, rails.geom) AS geom,
        abs(degrees(
            ST_Azimuth(ST_StartPoint(roads.geom), ST_EndPoint(roads.geom)) - 
            ST_Azimuth(ST_StartPoint(rails.geom), ST_EndPoint(rails.geom))
        )::decimal % 180) AS crossing_angle
    FROM way_geoms AS roads
    JOIN way_geoms AS rails ON (roads.geom && rails.geom)
    WHERE roads.tags ? 'highway'
      AND rails.tags ? 'railway'
      AND ST_Crosses(roads.geom, rails.geom)
),
filtered_intersections AS (
    SELECT geom 
    FROM raw_intersections
    WHERE crossing_angle > 20 AND crossing_angle < 160
),
clustered_points AS (
    SELECT 
        geom,
        ST_ClusterDBSCAN(geom, eps := 0.002, minpoints := 1) OVER() AS cluster_id -- 200 metrow
    FROM filtered_intersections
)
SELECT 
    ROW_NUMBER() OVER () AS id,
    ST_Centroid(ST_Collect(geom)) AS geom,
    COUNT(*) AS source_points_count
FROM clustered_points
GROUP BY cluster_id;