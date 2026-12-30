library(dplyr)

prep_aspirin_data <- function(raw_path = "data/raw_data/Aspirin.csv", 
                              processed_path = "data/processed_data/cleaned_aspirin_data.csv") {
  
  if(!file.exists(raw_path)) stop("Raw data not found at: ", raw_path)
  
  dataset <- read.csv(raw_path, sep=";", header=TRUE)
  
  # Remove index column (Id) unconditionally as per original script
  dataset <- dataset[, -1]
  
  names(dataset)[3] <- "Smoking"
  
  dataset$Smoking[dataset$Smoking == "Yes"] <- "Smoker"
  dataset$Smoking[dataset$Smoking == "No"] <- "Non-Smoker"
  
  dataset$Group <- as.factor(dataset$Group)
  dataset$HeartAttack <- as.factor(dataset$HeartAttack)
  dataset$Smoking <- as.factor(dataset$Smoking)
  dataset$Age <- as.factor(dataset$Age)
  
  write.csv(dataset, file = processed_path, row.names = FALSE)
  return(dataset)
}
