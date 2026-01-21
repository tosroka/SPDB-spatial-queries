SELECT 
    h.id, 
    ST_Distance(h.geom::geography, r.geom::geography) as dist
FROM nodes h
CROSS JOIN LATERAL (
  SELECT id, geom 
  FROM ways 
  WHERE tags ? 'highway' 
  ORDER BY ways.geom <-> h.geom 
  LIMIT 1
) r
WHERE h.tags->'emergency' = 'fire_hydrant'
AND ST_Distance(h.geom::geography, r.geom::geography) > 5
ORDER BY dist DESC;

