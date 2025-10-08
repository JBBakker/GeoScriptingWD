install.packages('sf')
install.packages('spatialEco')
library(sf)
library(spatialEco)

heatMap <- function(){
  # Creates a kernal density estimate of the elephant location points in the spatial data frame
  
  # Use own getElephants function which returns the spatial data frame of elephant points
  sf_elephantPoints <- getElephants()
  
  # create the kde with resolution 100
  kde <- sf.kde(x = sf_elephantPoints, res = 100)
  
  # Write to raster
  writeRaster(kde, './kernalDensityRaster.tif', filetype = 'GTiff', overwrite = TRUE)
  
  #return(kde)
}

# Call function
elephantHeatMap <- heatmap()