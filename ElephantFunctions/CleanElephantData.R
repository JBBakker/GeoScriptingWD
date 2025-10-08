install.packages('sf')
library(sf)

getElephantsData <- function(){
  data_folder <- 'data/'
  # Read elephant csv
  elephantPoints_path <- paste0(data_folder, 'elephants_WelgevondenGameReserve_2018-2021.csv')
  elephantPointsDF <- read.csv(elephantPoints_path)
  
  elephantDescription_path <- paste0(data_folder, 'elephants_WelgevondenGameReserve.csv')
  elephantDescriptionDF <- read.csv(elephantDescription_path)
  
  # Merge both elephant data.frames to include Names, Sex in main table
  elephantPointsMerged <- merge(elephantPointsDF, elephantDescriptionDF, by = "Tag")
  
  # Create st object from merged data.frame
  sf_elephantPoints <- st_as_sf(elephantPointsMerged, coords=c('Longitude', 'Latitude'), crs=4326)
  
  sf_elephantPoints <- st_transform(sf_elephantPoints, crs=32735)
  
  # Write to geopackage
  # st_write(sf_elephantPoints, './elephantPoints.gpkg')
  
  return(sf_elephantPoints)
}
