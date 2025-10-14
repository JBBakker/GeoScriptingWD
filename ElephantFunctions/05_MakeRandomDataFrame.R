make_random_data_frame <- function(size, path_shapefile, timestamp_start, timestamp_end) {
  
  # Convert timestamps to POSIXct if they aren't already
  timestamp_start <- as.POSIXct(timestamp_start, tz = "UTC")
  timestamp_end <- as.POSIXct(timestamp_end, tz = "UTC")
  
  # Create empty data frame
  df <- data.frame(X = numeric(size), Y = numeric(size))
  
  # Fill coordinates using random points from shapefile
  for (i in 1:size) {
    coords <- takes_random_point(path_shapefile)
    df[i, "X"] <- coords[1, "X"]
    df[i, "Y"] <- coords[1, "Y"]
  }
  
  # Add random timestamps
  random_seconds <- runif(size, 0, as.numeric(difftime(timestamp_end, timestamp_start, units = "secs")))
  df$timestamp <- timestamp_start + random_seconds
  
  # Read shapefile quietly
  shp <- st_read(path_shapefile, quiet = TRUE)
  
  # Convert df to sf object with same CRS as shapefile
  points_sf <- st_as_sf(df, coords = c("X", "Y"), crs = st_crs(shp))
  
  # Reproject to EPSG:32735
  points_sf <- st_transform(points_sf, crs = 32735)
  
  return(points_sf)
}
