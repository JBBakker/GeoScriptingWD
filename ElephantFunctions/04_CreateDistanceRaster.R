library(terra)
library (sf)

createDistanceRaster <- function(in_vector, ext_vector, resolution = 100, output_path = NULL) {
  # Creates a distance raster (dist to closest feat. in in_vector). 
  # Both vectors are expected to be sf or SpatVector.
  # Extend is determined by bounding box of ext_vector.
  # Resolution is determined by resolution (in meters)
  # https://www.rdocumentation.org/packages/terra/versions/0.2-9/topics/distance
  
  # Example usage:
  #   in_vector <- st_read("data/GIS/WGR_Roads_OCT2019.shp")
  #   ext_vector <- st_read("data/GIS/WGR_Boundary_New_Apr15.shp")
  #   rast <- createDistanceRaster(in_vector, ext_vector, resolution=100,  output_path="data/interim/roads_dist_raster_00.tif")
  
  # Ensure the input is a SpatVector
  if (!inherits(in_vector, "SpatVector")) {
    in_vector <- vect(in_vector)
  }
  if (!inherits(ext_vector, "SpatVector")) {
    ext_vector <- vect(ext_vector)
  }

  # Reproject to EPSG:32735 (UTM Zone 35S)
  in_vector <- project(in_vector, "EPSG:32735")
  ext_vector <- project(ext_vector, "EPSG:32735")

  # Create raster template covering extent of ext_vector
  r_template <- rast(ext_vector, res = resolution)

  # Compute Euclidean distance to nearest feature
  distance_raster <- distance(r_template, in_vector)

  # Save to file if path provided
  if (!is.null(output_path)) {
    writeRaster(distance_raster, output_path)
  }

  return(distance_raster)
}


