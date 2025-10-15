createCyclicalTime <- function(in_df, timestamp_col) {
  # Transform a time attribute in a dataframe to cyclical time
  
  # Extract hour from timestamp column
  in_df$Hour <- lubridate::hour(in_df[[timestamp_col]])
  
  # Cyclical encoding
  in_df$Hour_sin <- sin(2 * pi * in_df$Hour / 24)
  in_df$Hour_cos <- cos(2 * pi * in_df$Hour / 24)
  
  return(in_df)
}