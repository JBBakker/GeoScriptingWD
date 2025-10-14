make_random_data_frame <- function(size, path_shapefile, timestamp_start, timestamp_end) {
  
  # Convert timestamps to POSIXct if they aren't already
  timestamp_start <- as.POSIXct(timestamp_start, tz = "UTC")
  timestamp_end <- as.POSIXct(timestamp_end, tz = "UTC")
  
  # Create empty data frame
  df <- data.frame(X = numeric(size), Y = numeric(size))
  
  # Fill coordinates using random points from shapefile
  shp <- st_read(path_shapefile, quiet = TRUE)
  point <- st_sample(shp, size = size, type="random", quiet = TRUE)
  coords <- st_coordinates(point, quiet = TRUE)
  
  df <- data.frame(X = coords[, "X"], Y = coords[, "Y"])
  
  # Add random timestamps
  random_seconds <- runif(size, 0, as.numeric(difftime(timestamp_end, timestamp_start, units = "secs")))
  df$TimeStamp <- timestamp_start + random_seconds
  
  # Add cyclical time columns to dataframe
  df <- createCyclicalTime(df, "TimeStamp")
  
  # Read shapefile quietly
  shp <- st_read(path_shapefile, quiet = TRUE)
  
  # Convert df to sf object with same CRS as shapefile
  points_sf <- st_as_sf(df, coords = c("X", "Y"), crs = st_crs(shp))
  
  # Reproject to EPSG:32735
  points_sf <- st_transform(points_sf, crs = 32735)
  
  return(points_sf)
}
