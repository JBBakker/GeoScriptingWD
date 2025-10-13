accom_path <- "data/GIS/staff_accommodation_UTM35S.shp"
lodges_path <- "data/GIS/Sites_UTM35S_lodges.shp"

retrieveSettlementData <- function(accom_path, lodges_path) {
  accom_sf <- st_read(accom_path)
  lodges_sf <- st_read(lodges_path)
  
  sf_settlements <- rbind(lodges_sf[, "geometry"], accom_sf[, "geometry"])
  
  sf_settlements <- st_transform(sf_settlements, crs=32735)
  
  return(sf_settlements)
}

