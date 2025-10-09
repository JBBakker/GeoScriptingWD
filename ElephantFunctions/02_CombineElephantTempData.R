combineElephantTempData <- function(elephantData, tempData) {
  # Convert elephant time to date
  elephantData$Date <- as.POSIXct(elephantData$TimeStamp..UTC., format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  elephantData$Date <- as.Date(elephantData$Date)
  
  # Create date column in tempData
  tempData$Date <- as.Date(tempData$Date)
  
  
  elephantData <- elephantData %>%
    left_join(tempData, by="Date")
  
  # Remove unnecessary columns
  elephantData <- subset(elephantData, select = -c(Species, Date))
}
