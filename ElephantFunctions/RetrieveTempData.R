library(dplyr)

RetrieveTempData <- function() {
    # Get csvs from data folder
    data_path = "data/weather/Biomonitoring Camp/"
    files <- list.files(path=data_path, pattern = "\\.csv$")

    # Init heat_index dataframe to store combined data
    heat_index_combined <- data.frame()

    for (file in files) {
        path <- paste(data_path, file, sep = '')
        df <- read.csv(path)

        # Extract Time and Heat Index columns
        df_heat_index <- df[, c('Time', "Heat.Index")]
        df_heat_index$Time <- as.POSIXct(df_heat_index$Time, format = '%m/%d/%Y %H:%M')

        # Get time between 07 and 19
        df_heat_index_between_07_19 <- df_heat_index[format(df_heat_index$Time, '%H') >= "07" & format(df_heat_index$Time, '%H') < '19',]

        # Compute average Heat Index per Date
        df_daily_avg <- df_heat_index_between_07_19 %>%
            group_by(Date) %>%
            summarise(Avg_Heat_Index = mean(Heat.Index, na.rm = TRUE)) %>%
            mutate(SourceFile = basename(file))
        
        # Add to combined dataframe
        heat_index_combined <- bind_rows(heat_index_combined, df_daily_avg)
    }
    return(heat_index_combined)
}
