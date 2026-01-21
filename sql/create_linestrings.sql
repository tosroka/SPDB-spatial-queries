ALTER TABLE ways ADD COLUMN geom geometry(LineString, 4326);

UPDATE ways w
SET geom = sub.way_geom
FROM (
    SELECT 
        wn.way_id, 
        ST_MakeLine(n.geom ORDER BY wn.sequence_id) AS way_geom
    FROM way_nodes wn
    JOIN nodes n ON wn.node_id = n.id
    GROUP BY wn.way_id
) AS sub
WHERE w.id = sub.way_id;

CREATE INDEX idx_ways_geom ON ways USING GIST (geom);