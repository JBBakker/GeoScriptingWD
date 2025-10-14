createHeatMap <- function(sf_elephantPoints, resolution = 1000){
  # Creates a kernal density estimate of the elephant location points in the spatial data frame
  
  # create the kde with specified resolution resolution 
  kde <- sf.kde(x = sf_elephantPoints, res = resolution)
  return(kde)
}