SELECT 
    rm.relation_id,
    r.tags->'name' AS building_name,
    ST_BuildArea(ST_Collect(w.geom)) AS geom
FROM relations r
JOIN relation_members rm ON r.id = rm.relation_id
JOIN ways w ON rm.member_id = w.id
WHERE r.tags->'type' = 'multipolygon'
  AND r.tags ? 'building'
GROUP BY rm.relation_id, r.tags
HAVING ST_NumInteriorRings(ST_BuildArea(ST_Collect(w.geom))) > 0;