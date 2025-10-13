takes_random_point <- function(Shapefilepath) {
    shp <- st_read(Shapefilepath)

    # using st_sample(type"random") a random point is sampled
    point <- st_sample(shp, size = 1, type="random")
    
    coords <- st_coordinates(point)

    return(coords)

}