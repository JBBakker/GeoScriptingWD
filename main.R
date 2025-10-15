source("config.R")

# Get data for covariates
settlement_data <- retrieveSettlementData(accommodation_path, lodges_path)
roads_data <- st_read(roads_path)
elevation_rast <- rast(elevation_path)

# Get extent vector
extent_vector <- st_read(ext_vector_path)

# Create distance rasters for roads and settlements
distance_to_roads_rast <- createDistanceRaster(roads_data, extent_vector)
distance_to_settlements_rast <- createDistanceRaster(settlement_data, extent_vector)

# Load trained model
final_model <- readRDS("models/elephant_model_00.rds")

# Combine covariate-rasters to use when running model
rasters_list <- list(
  dist_roads = distance_to_roads_rast,
  dist_settlements = distance_to_settlements_rast,
  elevation = elevation_rast)
covariate_df <- prepare_covariate_df(rasters_list, 1000)

# Create raster for dashboard
  result_raster <- create_elephant_raster(
   model = final_model,
   covariate_df = covariate_df,   # dataframe with x, y, and covariate columns
   temp = 20,
   time = strptime("10:00", "%H:%M"),
   res = 1000,
   output_path = "model_prediction.tif"
  )

plot(result_raster)