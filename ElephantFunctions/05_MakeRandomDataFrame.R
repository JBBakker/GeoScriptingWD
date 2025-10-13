make_random_data_frame <- function(size, path_shapefile, plot_result = FALSE) {
    library(sf)
    source("ElephantFunctions/04_TakesRandomLoc.R")
    df <- data.frame(X = numeric(size), Y = numeric(size))
    for (i in 1:size){
        coords <- takes_random_point(path_shapefile)
        
        df[i,"X"] <- coords[1,"X"]
        df[i,"Y"] <- coords[1,"Y"] 
    }
    if (plot_result) {
        # Read shapefile quietly
        shp <- st_read(path_shapefile, quiet = TRUE)
    
        # Convert df to sf object with same CRS
        points_sf <- st_as_sf(df, coords = c("X", "Y"), crs = st_crs(shp))
    
        # Plot polygon and points
        plot(st_geometry(shp), col = "blue", main = "Random Points dist")
        plot(st_geometry(points_sf), col = "red", pch = 19, add = TRUE)
    }

    return (df)
}