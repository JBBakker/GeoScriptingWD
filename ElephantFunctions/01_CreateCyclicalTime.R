CreateCyclicalTime <- function(){
  
  
  
}


elephantPointsDF$TimeStamp <- as.POSIXct(elephantPointsDF$TimeStamp..UTC., format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

# Extract hour from timestamp
elephantPointsDF$Hour <- hour(elephantPointsDF$TimeStamp)

# Cyclical encoding
elephantPointsDF$Hour_sin <- sin(2 * pi * elephantPointsDF$Hour / 24)
elephantPointsDF$Hour_cos <- cos(2 * pi * elephantPointsDF$Hour / 24)