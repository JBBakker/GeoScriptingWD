library(terra)
library (sf)

createDistanceRaster <- function(in_vector, ext_vector, resolution = 100, output_path = NULL) {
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

in_vector <- st_read("data/GIS/Points_of_interest.shp")
ext_vector <- st_read("data/GIS/WGR_Boundary_New_Apr15.shp")

rast <- createDistanceRaster(in_vector, ext_vector, output_path="data/interim/points_of_interest_dist_raster_01.tif")

