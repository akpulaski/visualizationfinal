library(dplyr)
library(readr)
raw.data <- read_csv("Downloads/obesity_raw.csv")


territories <- c("US", "PR", "GU", "VI")

#remove non-states, out of scope for map
raw.data <- raw.data %>%
  filter(!locationabbr %in% territories)

#remove nas from the percentage row
raw.data <- raw.data %>%
  filter(!is.na(data_value))

#remove non-reported data from stratification
raw.data <- raw.data %>%
  filter(stratification1 != "Data not reported")

#observations reduced from 21560 to 17335

#record into new file cleaned data
write.csv(raw.data, "~/Desktop/obesity_clean.csv", row.names = FALSE)
