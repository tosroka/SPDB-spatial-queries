SELECT 
    shops.brand_name, 
    COUNT(*) AS frequency
FROM (
    SELECT id, geom 
    FROM ways 
    WHERE tags->'amenity' = 'school'  AND id != 194712915
    UNION ALL
    SELECT id, geom 
    FROM nodes 
    WHERE tags->'amenity' = 'school'  AND id != 194712915
) AS schools
CROSS JOIN LATERAL (
    SELECT 
        COALESCE(s.tags->'brand', s.tags->'name') AS brand_name
    FROM (
        SELECT tags, geom FROM nodes WHERE tags ? 'shop'
        UNION ALL
        SELECT tags, geom FROM ways WHERE tags ? 'shop'
    ) AS s
    WHERE s.tags->'brand' IS NOT NULL OR s.tags->'name' IS NOT NULL
    ORDER BY s.geom <-> schools.geom
    LIMIT 1
) AS shops
GROUP BY shops.brand_name
ORDER BY frequency DESC;