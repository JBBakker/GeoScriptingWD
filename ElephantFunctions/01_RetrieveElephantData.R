retrieveElephantsData <- function(elephantPoints_path, elephantDescription_path){
  # Read elephant csv 
  
  # elephantPoints_path <- paste0(data_path, 'elephants_WelgevondenGameReserve_2018-2021.csv')
  elephantPointsDF <- read.csv(elephantPoints_path)
  
  # elephantDescription_path <- paste0(data_path, 'elephants_WelgevondenGameReserve.csv')
  elephantDescriptionDF <- read.csv(elephantDescription_path)
  
  elephantPointsDF$TimeStamp <- as.POSIXct(elephantPointsDF$TimeStamp..UTC., format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  
  # Extract hour from timestamp
  elephantPointsDF$Hour <- hour(elephantPointsDF$TimeStamp)
  
  # Cyclical encoding
  elephantPointsDF$Hour_sin <- sin(2 * pi * elephantPointsDF$Hour / 24)
  elephantPointsDF$Hour_cos <- cos(2 * pi * elephantPointsDF$Hour / 24)
  
  
  # Merge both elephant data.frames to include Names, Sex in main table
  elephantPointsMerged <- merge(elephantPointsDF, elephantDescriptionDF, by = "Tag")
  
  # Create st object from merged data.frame
  sf_elephantPoints <- st_as_sf(elephantPointsMerged, coords=c('Longitude', 'Latitude'), crs=4326)
  
  # Transform to correct crs
  sf_elephantPoints <- st_transform(sf_elephantPoints, crs=32735)
  
  # Write to geopackage
  # st_write(sf_elephantPoints, './elephantPoints.gpkg')
  
  return(sf_elephantPoints)
}
