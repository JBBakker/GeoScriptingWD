library(sf)
library(dplyr)
library(sf)
library(spatialEco)

source("ElephantFunctions/00_RetrieveTemperatureData.R")
source("ElephantFunctions/01_RetrieveElephantData.R")
source("ElephantFunctions/02_CombineElephantTempData.R")
source("ElephantFunctions/03_CreateHeatmap")

# Define paths
temperatureDataFolder = "data/weather/Biomonitoring Camp/"
elephantsPointsCsv = "data/elephants_WelgevondenGameReserve_2018-2021.csv"
elephantsDescriptionCsv = "data/elephants_WelgevondenGameReserve.csv"

# Get elephant and temperature data
elephantData <- retrieveElephantsData(elephantsPointsCsv, elephantsDescriptionCsv)
temperatureData <- retrieveTemperatureData(temperatureDataFolder)

# Combine elephant and temperature data
elephantTempData <- combineElephantTempData(elephantData, temperatureData)