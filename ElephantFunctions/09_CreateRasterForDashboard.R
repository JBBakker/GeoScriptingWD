# Install and load required packages if not already installed
packages <- c("dplyr", "terra")
for (pkg in packages) {
  if (!require(pkg, character.only = TRUE)) {
    message(paste("Installing missing package:", pkg))
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  } else {
    message(paste("Package already installed:", pkg))
  }
}   

create_elephant_raster <- function(model, covariate_df, temp = NULL, time = NULL, res = NULL, output_path = "elephant_heatmap.tif") {
  
  # 1. Get the predictor names used in the model (exclude intercept)
  # Stores the names of the variables used in the model, excluding the intercept
  selected_vars <- names(coef(model))[-1]
  
  # 2. Keep only columns that match model predictors (excluding temperature/time)
  # Select covariates used in the model, excluding temperature and time
  raster_covariates <- setdiff(selected_vars, c("Time", "Temperature"))
  # Keep only those columns from the dataframe
  raster_df <- covariate_df[, intersect(names(covariate_df), raster_covariates), drop = FALSE]

  # 3. Add temperature and time columns 
  # Ensure that when slider value of temperature and time in dashboard can be adjusted
  if("Temperature" %in% selected_vars) raster_df$Temperature <- temp
  if("Time" %in% selected_vars) raster_df$Time <- time

  # 4. Ensure that raster resolution can be changed by sliders in dashboard
  # If res is NULL, keep original resolution; otherwise, aggregate to new resolution
  if(!is.null(res)) {
    raster_stack <- aggregate(raster_stack, fact = res, fun = mean)
  }

  # 5. Predict probabilities for each raster cell
  # Compute probability for each raster cell based on the regression model and values in the raster
  raster_df$prob <- predict(model, newdata = raster_df, type = "response")
  
  # 6. Convert prediction to raster
  # Creates a spatial raster with probability values for each cell
  prob_raster <- rast(raster_df[, c("x", "y", "prob")], type = "xyz")
  
  # 7. Save as GeoTIFF, so that it can be loaded into dashboard
  writeRaster(prob_raster, filename = output_path, overwrite = TRUE)
  
  return(prob_raster)
}

# Use in main.R
elephant_raster <- create_elephant_raster_df(
  model = final_model,
  covariate_df = covariate_df,   # dataframe with x, y, and covariate columns (excluding sliders)
  temp = input$temp,
  time = input$time,
  res = input$res,
  output_path = "elephant_heatmap.tif"
)