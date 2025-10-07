RetrieveTempData <- function() {
    # weather2018_01_to_2018_04 <- read.csv("data/welgevondenkp_2018-01-01_2018-04-01.csv")
    # weather2018_04_to_2018_07 <- read.csv("data/welgevondenkp_2018-04-01_2018-07-01.csv")
    # weather2018_07_to_2018_10 <- read.csv("data/welgevondenkp_2018-07-01_2018-10-01.csv")
    
    files <- list.files(path="data/", pattern = "\\.csv$")
    #print(files)
    heat_index_all <- list()

    for (file in files) {
        #print(file)
        path <- paste('data/', file, sep = '')
        df <- read.csv(path)
        df_heat_index <- df[, c('Time', "Heat.Index")]
        print(df_heat_index)
        df_heat_index$Time <- as.POSIXct(df_heat_index$Time, format = '%d/%m/%Y %H:%M')
        df_heat_index <- df_heat_index[format(df_heat_index$Time, '%H') >= "07" & format(df_heat_index$Time, '%H') < '19',]
        #Make one dataset
        heat_index_all[[length(heat_index_all) + 1]] <- df_heat_index
    }
    
    return(heat_index_all)
}
