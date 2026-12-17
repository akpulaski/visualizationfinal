# Adult Obesity Prevalence & Demographic Disparities

DATA 824 (Data Visualization and Acquisition) final project — a Shiny app exploring
U.S. adult obesity prevalence and how it varies across states, time, and demographic
groups.

## Data source

[CDC Nutrition, Physical Activity, and Obesity - Behavioral Risk Factor Surveillance
System](https://data.cdc.gov/Nutrition-Physical-Activity-and-Obesity/Nutrition-Physical-Activity-and-Obesity-Behavioral/hn4x-zwk7),
pulled via the Socrata API, filtered to the "Percent of adults aged 18 years and older
who have obesity" indicator. Covers 2011–2024 across all 50 states + DC, broken out
by Age, Sex, Race/Ethnicity, Income, and Education.

## Data cleaning

`clean_data.R` takes `data/obesity_raw.csv` and produces `data/obesity_clean.csv`:

- Drops the national aggregate row and territories (PR, GU, VI) — state-level focus only
- Drops rows with a suppressed `data_value` (missing because BRFSS withholds estimates
  based on small subgroup sample sizes — classified as missing-at-random, since
  missingness is driven by an observed variable, sample size, not the obesity rate itself)
- Drops the "Data not reported" income bucket (respondent non-disclosure, not a real
  income bracket)

## Running the app

```r
install.packages(c("shiny", "dplyr", "ggplot2", "usmap", "scales"))
shiny::runApp(".")
```

## App structure

- **Map** — state-level obesity prevalence for a selected year
- **Trend Over Time** — national average obesity prevalence, 2011–2024
- **Demographic Breakdown** — obesity prevalence by a selected demographic lens
  (Age, Sex, Race/Ethnicity, Income, or Education) for a selected year
- **Disparity Over Time** — one line per group in the selected demographic lens across
  2011–2024, to show whether gaps are widening or closing (ignores the year slider)

## Files

- `app.R` — the Shiny app
- `clean_data.R` — cleaning script; rerun it to rebuild `data/obesity_clean.csv`
- `data/obesity_raw.csv` — raw extract from the CDC API
- `data/obesity_clean.csv` — cleaned data the app reads
