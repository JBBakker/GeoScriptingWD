createHeatMap <- function(sf_elephantPoints){
  # Creates a kernal density estimate of the elephant location points in the spatial data frame
  
  # create the kde with resolution 100
  kde <- sf.kde(x = sf_elephantPoints, res = 1000)
  return(kde)
}