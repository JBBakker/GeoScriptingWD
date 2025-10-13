dataPreparationForModel <- function(elephantData, noElephantData) {
    # Add extra column to both datasets indicating whether the location is an elephant or non-elephant location (1 = elephant present, 0 = no elephant present) to both data sets 
    elephantData$Elephant <- 1 
    noElephantData$Elephant <- 0 
    # Combine elephant and non-elephant datasets into one dataset 
    elephantData <- bind_rows(elephantData, noElephantData)

    # Splitting of training and testing data sets for model reaction (training data) and model accuracy (testing data) 
    # Setting seed for reproducibility 
    set.seed(42) # can alter this seed to any number 
    # Creating index for splitting the data; 80% training data and 20% testing data 
    train_index <- createDataPartition(elephantData$Elephant, p = 0.8, list = FALSE) 
    # Separating the training data from the elephant data (80% of elephant data) 
    trainElephantData <- elephantData[train_index, ] 
    # Separating the testing data from the elephant data (20% of elephant data) 
    testElephantData <- elephantData[-train_index, ] 

    # Standardizing the numeric values within the model so that magnitude of coefficient in model can be compared to each other 
    # Calculate mean and standard deviation of every column of the training data 
    train_means <- sapply(trainElephantData, mean, na.rm = TRUE) 
    train_sds   <- sapply(trainElephantData, sd, na.rm = TRUE) 
    # Standardize training data 
    trainElephantData <- scale(trainElephantData, center = train_means, scale = train_sds) 
    # Standardize test data using training means and standard deviations, this is done with the training data’s means and standard deviations, because the testing data is treated as is doesn’t exist yet
    testElephantData <- scale(testElephantData, center = train_means, scale = train_sds) 

    return(trainElephantData, testElephantData)
}