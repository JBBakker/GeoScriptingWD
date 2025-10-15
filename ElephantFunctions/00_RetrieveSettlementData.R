retrieveSettlementData <- function(accom_path, lodges_path) {
  #' Retrieve and combine settlement dataframes
  #'
  #'Input: Two paths for settlement shapefiles, such as accommodation and lodges
  #'Output: One sf dataframe of both combined geometries in the correct crs

  accom_sf <- st_read(accom_path)
  lodges_sf <- st_read(lodges_path)
  
  sf_settlements <- rbind(lodges_sf[, "geometry"], accom_sf[, "geometry"])
  
  sf_settlements <- st_transform(sf_settlements, crs=32735)
  
  return(sf_settlements)
}

