# if (!require(sf)) {install.packages("sf", dependencies = TRUE) 
# library(sf) } else { library(sf) }

# if (!require(dplyr)) {install.packages("dplyr", dependencies = TRUE) 
# library(dplyr) } else { library(dplyr) }

# if (!require(spatialEco)) {install.packages("spatialEco", dependencies = TRUE) 
# library(spatialEco) } else { library(spatialEco) }

# if (!require(terra)) {install.packages("terra", dependencies = TRUE) 
# library(terra) } else { library(terra) }


source("ElephantFunctions/00_RetrieveTemperatureData.R")
source("ElephantFunctions/01_RetrieveElephantData.R")
source("ElephantFunctions/02_CombineElephantTempData.R")
source("ElephantFunctions/03_CreateHeatmap.R")
source("ElephantFunctions/04_TakesRandomLoc.R")
source("ElephantFunctions/05_MakeRandomDataFrame.R")

# Define paths
temperatureDataFolder = "data/weather/Main Gate/"
elephantsPointsCsv = "data/elephants_WelgevondenGameReserve_2018-2021.csv"
elephantsDescriptionCsv = "data/elephants_WelgevondenGameReserve.csv"
Shapefile_borders = "data/GIS/WGR_Boundary_New_Apr15.shp"

# Get elephant and temperature data
elephantData <- retrieveElephantsData(elephantsPointsCsv, elephantsDescriptionCsv)
temperatureData <- retrieveTemperatureData(temperatureDataFolder)

# Combine elephant and temperature data
elephantTempData <- combineElephantTempData(elephantData, temperatureData)

# Remove rows without geom
elephantTempData <- elephantTempData[!is.na(elephantTempData$geometry), ]

df <- make_random_data_frame(100, Shapefile_borders)
print(df)







