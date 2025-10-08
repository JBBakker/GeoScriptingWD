library(dplyr)

RetrieveTempData <- function() {
  # Path to temperature data folder
  data_path <- "data/weather/Biomonitoring Camp/"
  files <- list.files(path = data_path, pattern = "\\.csv$", full.names = TRUE)
  
  # Initialize combined dataframe
  daily_heat_index_combined <- data.frame()
  
  for (file in files) {
    # Read CSV
    df <- tryCatch({
      read.csv(file, check.names = FALSE, stringsAsFactors = FALSE)
    }, error = function(e) {
      message(paste("Failed to read", file, ":", e$message))
      return(NULL)
    })
    if (is.null(df)) next
    
    # Detect date format (some use %m/%d/%Y %H:%M, others use %Y-%m-%d %H:%M:%S).
    if (grepl("/", df$Time[1])) {
      # Format: "1/1/2018 0:00"
      df$Time <- as.POSIXct(df$Time, format = "%m/%d/%Y %H:%M", tz = "UTC")
    } else {
      # Format: "2018-04-01 00:00:00"
      df$Time <- as.POSIXct(df$Time, format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
    }
    
    # Keep only Time and Heat Index
    heat_per_minute <- df[, c("Time", "Heat Index")]
    
    # Filter between 07:00 and 19:00
    heat_between_07_19 <- heat_per_minute[
      format(heat_per_minute$Time, "%H") >= "07" &
        format(heat_per_minute$Time, "%H") < "19", ]
    
    # Compute daily average
    df_daily_avg <- heat_between_07_19 %>%
      mutate(Date = as.Date(Time)) %>%
      group_by(Date) %>%
      summarise(Avg_Heat_Index = mean(`Heat Index`, na.rm = TRUE), .groups = "drop")
    
    # Add to combined dataframe
    daily_heat_index_combined <- bind_rows(daily_heat_index_combined, df_daily_avg)
  }
  
  return(daily_heat_index_combined)
}

data <- RetrieveTempData()