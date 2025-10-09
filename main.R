library(sf)
library(dplyr)
library(spatialEco)
library(terra)

source("ElephantFunctions/00_RetrieveTemperatureData.R")
source("ElephantFunctions/01_RetrieveElephantData.R")
source("ElephantFunctions/02_CombineElephantTempData.R")
source("ElephantFunctions/03_CreateHeatmap.R")

# Define paths
temperatureDataFolder = "data/weather/Main Gate/"
elephantsPointsCsv = "data/elephants_WelgevondenGameReserve_2018-2021.csv"
elephantsDescriptionCsv = "data/elephants_WelgevondenGameReserve.csv"

# Get elephant and temperature data
elephantData <- retrieveElephantsData(elephantsPointsCsv, elephantsDescriptionCsv)
temperatureData <- retrieveTemperatureData(temperatureDataFolder)

# Combine elephant and temperature data
elephantTempData <- combineElephantTempData(elephantData, temperatureData)

# Remove rows without geom
elephantTempData <- elephantTempData[!is.na(elephantTempData$geometry), ]

for (i in unique(elephantTempData$Quartile)) {
  pointsInQuartile <- elephantTempData[elephantTempData$Quartile == i, ]
  pointsInQuartile <- pointsInQuartile[!is.na(pointsInQuartile$Quartile), ]
  raster <- createHeatMap(pointsInQuartile)
  
  rasterPath <- paste0("data/interim/elephantHeatMap_Heatindex_", i, ".tif")
  writeRaster(raster, rasterPath, filetype = 'GTiff', overwrite = TRUE)
}

for (i in unique(elephantTempData$Name)) {
  pointsPerElephant <- elephantTempData[elephantTempData$Name == i, ]
  raster <- createHeatMap(pointsPerElephant)
  
  rasterPath <- paste0("data/interim/elephantHeatMap_elephant_", i, ".tif")
  writeRaster(raster, rasterPath, filetype = 'GTiff', overwrite = TRUE)
}