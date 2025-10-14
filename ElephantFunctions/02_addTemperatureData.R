addTemperatureData <- function(in_data, datetime_col, temp_data, max_time_diff) {
  # Inputs:
  # - in_data -> sf dataframe with column datetime_col (as POSIXct)
  # - datetime_col -> name of the timestamp column
  # - temp_data -> dataframe with columns Time (POSIXct) and Heat_Index (numeric)
  # - max_time_diff -> maximum allowed difference in minutes between timestamps
  
  # Check columns
  if (!(datetime_col %in% names(in_data))) {
    stop(paste("Column", datetime_col, "not found in in_data"))
  }
  if (!("Time" %in% names(temp_data)) || !("Heat_Index" %in% names(temp_data))) {
    stop("temp_data must contain 'Time' and 'Heat_Index' columns")
  }
  
  # Sort temp_data by time
  temp_data <- temp_data[order(temp_data$Time), ]
  
  # Extract vectors
  in_times <- in_data[[datetime_col]]
  temp_times <- temp_data$Time
  
  # Find position of nearest earlier timestamp
  idx_before <- findInterval(in_times, temp_times)
  
  # Determine which of the two closest (before/after) is nearer
  idx_after <- pmin(idx_before + 1, length(temp_times))
  
  # Compute time differences
  diff_before <- abs(difftime(in_times, temp_times[pmax(idx_before, 1)], units = "mins"))
  diff_after  <- abs(difftime(in_times, temp_times[idx_after], units = "mins"))
  
  # Pick nearest (before or after)
  use_after <- diff_after < diff_before
  nearest_idx <- ifelse(use_after, idx_after, pmax(idx_before, 1))
  
  # Filter out values beyond max_time_diff
  min_diffs <- pmin(diff_before, diff_after)
  heat_index <- ifelse(min_diffs <= max_time_diff,
                       temp_data$Heat_Index[nearest_idx],
                       NA_real_)
  
  # Add to data
  in_data$Heat_Index <- heat_index
  return(in_data)
}