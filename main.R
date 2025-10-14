library(sf)
library(dplyr)
library(spatialEco)
library(terra)
library(epitools)
library(lubridate)
library(data.table)

source("ElephantFunctions/00_RetrieveSettlementData.R")
source("ElephantFunctions/00_RetrieveTemperatureData.R")
source("ElephantFunctions/01_CreateCyclicalTime.R")
source("ElephantFunctions/01_RetrieveElephantData.R")
source("ElephantFunctions/02_addTemperatureData.R")
source("ElephantFunctions/03_CreateHeatmap.R")
source("ElephantFunctions/04_CreateDistanceRaster.R")
source("ElephantFunctions/05_GetValueFromRaster.R")
source("ElephantFunctions/05_MakeRandomDataFrame.R")
source("ElephantFunctions/04_TakesRandomLoc.R")


# Define paths
temperature_data_folder = "data/weather/Main Gate/"
elephant_points_path = "data/elephants_WelgevondenGameReserve_2018-2021.csv"
elephant_attributes_path = "data/elephants_WelgevondenGameReserve.csv"
accommodation_path <- "data/GIS/staff_accommodation_UTM35S.shp"
lodges_path <- "data/GIS/Sites_UTM35S_lodges.shp"
roads_path <- "data/GIS/WGR_Roads_OCT2019.shp"
elevation_path <- "data/GIS/WGR_2m_DEM_3m_cell_Feb16.tif"
ext_vector_path <- "data/GIS/WGR_Boundary_New_Apr15.shp"


# Get and preprocess all data
elephant_point_data <- retrieveElephantsData(elephant_points_path, elephant_attributes_path)

temperature_data_list <- retrieveTemperatureData(temperature_data_folder)
temperature_data <- temperature_data_list$heat_index_data
daily_temp_data <- temperature_data_list$daily_data

settlement_data <- retrieveSettlementData(accommodation_path, lodges_path)
roads_data <- st_read(roads_path)
elevation_rast <- rast(elevation_path)
extent_vector <- st_read(ext_vector_path)

# Combine elephant and temperature data
elephant_data <- addTemperatureData(elephant_point_data, "TimeStamp", temperature_data, 30)

# Remove rows without geom
elephant_data <- elephant_data[!is.na(elephant_data$geometry), ]
elephant_data <- elephant_data[!is.na(elephant_data$Heat_Index), ]

# Get random points (points in park extent with a random timestamp)
timestamp_start = min(elephant_data$TimeStamp..UTC.)
timestamp_end = max(elephant_data$TimeStamp..UTC.)
random_data_frame <- make_random_data_frame(100, ext_vector_path, timestamp_start, timestamp_end)

# Add distance to roads column 
distance_to_roads_rast <- createDistanceRaster(roads_data, extent_vector)
elephant_data <- extractDistanceValues(distance_to_roads_rast, elephant_data, column_name = "dist_roads")

# Add distance to settlements column
distance_to_settlements_rast <- createDistanceRaster(settlement_data, extent_vector)
elephant_data <- extractDistanceValues(distance_to_settlements_rast, elephant_data, column_name = "dist_settlements")

# Add elevation column
elephant_data <- extractDistanceValues(elevation_rast, elephant_data, column_name = "elevation")

# Select variables within dataframe needed for the model
elephant_data <- subset(elephant_data, select = c(Heat_Index, dist_roads, dist_settlements, elevation, Hour_sin, Hour_cos))








# for (i in unique(elephantTempData$Quartile)) {
#   pointsInQuartile <- elephantTempData[elephantTempData$Quartile == i, ]
#   pointsInQuartile <- pointsInQuartile[!is.na(pointsInQuartile$Quartile), ]
#   raster <- createHeatMap(pointsInQuartile)
#   
#   rasterPath <- paste0("data/interim/elephantHeatMap_Heatindex_", i, ".tif")
#   writeRaster(raster, rasterPath, filetype = 'GTiff', overwrite = TRUE)
# }
# 
# for (i in unique(elephantTempData$Name)) {
#   pointsPerElephant <- elephantTempData[elephantTempData$Name == i, ]
#   raster <- createHeatMap(pointsPerElephant)
#   
#   rasterPath <- paste0("data/interim/elephantHeatMap_elephant_", i, ".tif")
#   writeRaster(raster, rasterPath, filetype = 'GTiff', overwrite = TRUE)
# }

