library(dplyr)

RetrieveTempData <- function() {
  #' Retrieve and Process Temperature Data
  #'
  #' Reads all CSV temperature files in the specified weather data folder,
  #' computes daily average heat index values between 07:00 and 19:00, and
  #' classifies each day into quartiles based on the distribution of daily
  #' averages.
  #'
  #' @details
  #' The function automatically detects date formats in the input files
  #' (supports `"%m/%d/%Y %H:%M"` and `"%Y-%m-%d %H:%M:%S"`), filters records
  #' within daylight hours (07:00–19:00), and calculates the daily mean
  #' heat index per file. After combining all datasets, it computes the
  #' 25th, 50th, and 75th percentiles (IQR1–IQR3) and assigns a quartile
  #' classification (`1`–`4`) for each day:
  #' \itemize{
  #'   \item 1 = below 25th percentile (coldest)
  #'   \item 2 = 25th–50th percentile
  #'   \item 3 = 50th–75th percentile
  #'   \item 4 = above 75th percentile (hottest)
  #' }
  #'
  #' @return A data frame with columns:
  #' \describe{
  #'   \item{Date}{Date of observation}
  #'   \item{Avg_Heat_Index}{Average daytime heat index for that day}
  #'   \item{Quartile}{Quartile classification (1–4)}
  #' }
  #' The quartile thresholds (`IQR1`, `IQR2`, `IQR3`) are stored as an
  #' attribute named `"IQRs"`.
  #'
  #' @examples
  #' \dontrun{
  #'   daily_data <- RetrieveTempData()
  #'   attr(daily_data, "IQRs")  # View IQR thresholds
  #' }
  #'
  #' @import dplyr
  #' @export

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
    
    # ---- Add IQR calculation and classification ----
    # Compute quartiles (25%, 50%, 75%)
    quants <- quantile(daily_heat_index_combined$Avg_Heat_Index, probs = c(0.25, 0.5, 0.75), na.rm = TRUE)
    IQR1 <- quants[1]
    IQR2 <- quants[2]
    IQR3 <- quants[3]
    
    # Classify each day: 0=coldest, 3=warmest
    daily_heat_index_combined <- daily_heat_index_combined %>%
      mutate(Quartile = case_when(
        Avg_Heat_Index < IQR1 ~ 1,
        Avg_Heat_Index < IQR2 ~ 2,
        Avg_Heat_Index < IQR3 ~ 3,
        TRUE ~ 4
      ))
  }
  
  return(daily_heat_index_combined)
}
