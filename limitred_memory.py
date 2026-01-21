from pyrosm import OSM
import geopandas as gpd
import resource
import time

start = time.time()
# MEMORY LIMIT TO 10MB
resource.setrlimit(resource.RLIMIT_AS, (1000*1000*1000, 1000*1000*1000))

osm = OSM("skierniewice.osm.pbf")

hydrants = osm.get_data_by_custom_criteria(custom_filter={"emergency": ["fire_hydrant"]})
roads = osm.get_network(network_type="all")

# Project to geometry that can be compared
hydrants = hydrants.to_crs(epsg=2180)
roads = roads.to_crs(epsg=2180)


hydrants_with_dist = gpd.sjoin_nearest(
    hydrants,
    roads[['id', 'geometry']],
    how="left",
    distance_col="dist"
)

result = hydrants_with_dist[hydrants_with_dist['dist'] > 5].copy()
result = result[['id_left', 'dist']].sort_values(by='dist', ascending=False)

print(result)
print("Time taken:",time.time()-start)