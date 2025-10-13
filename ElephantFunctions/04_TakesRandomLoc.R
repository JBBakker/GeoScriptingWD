takes_random_point <- function(Shapefilepath) {
    library(sf)
    shp <- st_read(Shapefilepath, quiet = TRUE)

    # using st_sample(type"random") a random point is sampled
    point <- st_sample(shp, size = 1, type="random", quiet = TRUE)
    
    coords <- st_coordinates(point, quiet = TRUE)

    return(coords)

}