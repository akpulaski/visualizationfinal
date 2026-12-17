library(dplyr)

raw <- read.csv("data/obesity_raw.csv", stringsAsFactors = FALSE)

territories <- c("US", "PR", "GU", "VI")

clean <- raw %>%
  filter(!locationabbr %in% territories) %>%
  filter(!is.na(data_value)) %>%
  filter(stratification1 != "Data not reported") %>%
  rename(
    year = yearstart,
    state_abbr = locationabbr,
    state = locationdesc,
    value = data_value,
    ci_low = low_confidence_limit,
    ci_high = high_confidence_limit,
    strat_category = stratificationcategory1,
    strat_value = stratification1
  ) %>%
  select(year, state_abbr, state, value, ci_low, ci_high, sample_size, strat_category, strat_value)

write.csv(clean, "data/obesity_clean.csv", row.names = FALSE)

cat("Rows before:", nrow(raw), "\n")
cat("Rows after:", nrow(clean), "\n")
cat("States:", length(unique(clean$state)), "\n")
cat("Years:", paste(range(clean$year), collapse = "-"), "\n")
