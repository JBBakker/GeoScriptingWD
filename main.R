# Define package names
packages <- c("sf", "dplyr", "spatialEco", "terra", "epitools", "lubridate", "shiny", "leaflet", "shinyTime")

# Install packages that are not yet installed
installed_packages <- packages %in% rownames(installed.packages())
if (any(installed_packages == FALSE)) {
  install.packages(packages[!installed_packages])
}

# Load packages
invisible(lapply(packages, library, character.only = TRUE))

# Load all functions from ElephantFunctions
invisible(lapply(list.files("ElephantFunctions", pattern = "\\.R$", full.names = TRUE), source))

# Define paths
temperature_data_folder = "data/weather/Main Gate/"
elephant_points_path = "data/elephants_WelgevondenGameReserve_2018-2021.csv"
elephant_attributes_path = "data/elephants_WelgevondenGameReserve.csv"
accommodation_path <- "data/GIS/staff_accommodation_UTM35S.shp"
lodges_path <- "data/GIS/Sites_UTM35S_lodges.shp"
roads_path <- "data/GIS/WGR_Roads_OCT2019.shp"
elevation_path <- "data/GIS/WGR_2m_DEM_3m_cell_Feb16.tif"
ext_vector_path <- "data/GIS/WGR_Boundary_New_Apr15.shp"

# Global variables
random_points_count <- 2000000

# Get and preprocess all data
elephant_data <- retrieveElephantsData(elephant_points_path, elephant_attributes_path)

temperature_data_list <- retrieveTemperatureData(temperature_data_folder)
temperature_data <- temperature_data_list$heat_index_data
daily_temp_data <- temperature_data_list$daily_data

settlement_data <- retrieveSettlementData(accommodation_path, lodges_path)
roads_data <- st_read(roads_path)
elevation_rast <- rast(elevation_path)
extent_vector <- st_read(ext_vector_path)

# Get random points (points in park extent with a random timestamp)
timestamp_start = min(elephant_data$TimeStamp..UTC.)
timestamp_end = max(elephant_data$TimeStamp..UTC.)
random_data_frame <- make_random_data_frame(random_points_count, ext_vector_path, timestamp_start, timestamp_end)

# Create distance rasters for roads and settlements
distance_to_roads_rast <- createDistanceRaster(roads_data, extent_vector)
distance_to_settlements_rast <- createDistanceRaster(settlement_data, extent_vector)

# Add values to both elephants data and random points data
addVariablesToData <- function(df){
  df <- addTemperatureData(df, "TimeStamp", temperature_data, 30)
  df <- df[!is.na(df$geometry), ]
  df <- df[!is.na(df$Heat_Index), ]
  
  df <- extractDistanceValues(distance_to_roads_rast, df, column_name = "dist_roads")
  df <- extractDistanceValues(distance_to_settlements_rast, df, column_name = "dist_settlements")
  df <- extractDistanceValues(elevation_rast, df, column_name = "elevation")
  
  df <- subset(df, select = c(Heat_Index, dist_roads, dist_settlements, elevation, Hour_sin, Hour_cos))
  df <- cbind(st_drop_geometry(df), st_coordinates(df))
  return(df)
}

elephant_data <- addVariablesToData(elephant_data)
random_data_frame <- addVariablesToData(random_data_frame)

# Prepare data for model
model_data <- dataPreparationForModel(elephant_data, random_data_frame)
trainElephantData <- model_data$trainingData
testElephantData <- model_data$testData
trainElephantData <- trainElephantData %>%
  select(-X, -Y) 
trainElephantData <- na.omit(trainElephantData)

# Prepare combined covariate-rasters for model usage
rasters_list <- list(
  dist_roads = distance_to_roads_rast,
  dist_settlements = distance_to_settlements_rast,
  elevation = elevation_rast)
covariate_df <- prepare_covariate_df(rasters_list, 1000)

# Create regression model
regression_model <- regressionModel(trainElephantData)
final_model <- regression_model$model
summary <- regression_model$summary
print(final_model)
print(summary)

# Evaluate model
testElephantData <- testElephantData %>%
  select(-X, -Y) 
testElephantData <- na.omit(testElephantData)
model_evaluation <- modelEvaluation(final_model, testElephantData)

# Data for dashboard
elephant_data$Elephant <- 1
random_data_frame$Elephant <- 0
combined <- bind_rows(elephant_data, random_data_frame)

# Create raster for dashboard
raster_dashboard <- create_elephant_raster(
  model = final_model,
  covariate_df = covariate_df,   # dataframe with x, y, and covariate columns (excluding sliders)
  temp = 20,
  time = strptime("10:00", "%H:%M"),
  res = 1000,
  output_path = "elephant_heatmap_dashboard.tif"
)