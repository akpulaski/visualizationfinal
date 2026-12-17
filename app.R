library(shiny)
library(dplyr)
library(ggplot2)
library(usmap)
library(scales)

obesity <- read.csv("data/obesity_clean.csv", stringsAsFactors = FALSE)

strat_categories <- setdiff(unique(obesity$strat_category), "Total")
year_range <- range(obesity$year)

ui <- fluidPage(
  titlePanel("Adult Obesity Prevalence & Demographic Disparities (BRFSS, 2011-2024)"),

  sidebarLayout(
    sidebarPanel(
      sliderInput("year", "Year",
                  min = year_range[1], max = year_range[2],
                  value = year_range[2], step = 1, sep = ""),
      selectInput("strat_category", "Demographic lens",
                  choices = strat_categories, selected = "Income"),
      helpText("The map and national trend use the overall (Total) rate for the selected year. ",
               "The Breakdown and Disparity Over Time tabs apply the demographic lens above ",
               "(Disparity Over Time ignores the year slider, since it plots all years at once).")
    ),

    mainPanel(
      tabsetPanel(
        tabPanel("Map", plotOutput("mapPlot", height = "500px")),
        tabPanel("Trend Over Time", plotOutput("trendPlot", height = "500px")),
        tabPanel("Demographic Breakdown", plotOutput("breakdownPlot", height = "500px")),
        tabPanel("Disparity Over Time", plotOutput("disparityPlot", height = "500px"))
      )
    )
  )
)

server <- function(input, output, session) {

  output$mapPlot <- renderPlot({
    plot_data <- obesity %>%
      filter(strat_category == "Total", year == input$year) %>%
      select(state, value)

    plot_usmap(data = plot_data, values = "value", regions = "states") +
      scale_fill_continuous(low = "#fee8c8", high = "#7f0000",
                             name = "Obesity %", label = comma) +
      labs(title = paste("Adult Obesity Prevalence by State,", input$year)) +
      theme(legend.position = "right")
  })

  output$trendPlot <- renderPlot({
    plot_data <- obesity %>%
      filter(strat_category == "Total") %>%
      group_by(year) %>%
      summarize(mean_value = mean(value))

    ggplot(plot_data, aes(x = year, y = mean_value)) +
      geom_line(color = "#7f0000", linewidth = 1) +
      geom_point(color = "#7f0000", size = 2) +
      labs(title = "National Average Adult Obesity Prevalence Over Time",
           x = "Year", y = "Obesity %") +
      theme_minimal(base_size = 14)
  })

  output$breakdownPlot <- renderPlot({
    plot_data <- obesity %>%
      filter(strat_category == input$strat_category, year == input$year) %>%
      group_by(strat_value) %>%
      summarize(mean_value = mean(value)) %>%
      arrange(mean_value)

    ggplot(plot_data, aes(x = reorder(strat_value, mean_value), y = mean_value)) +
      geom_col(fill = "#7f0000") +
      coord_flip() +
      labs(title = paste("Obesity Prevalence by", input$strat_category, "-", input$year),
           x = NULL, y = "Obesity %") +
      theme_minimal(base_size = 14)
  })

  output$disparityPlot <- renderPlot({
    plot_data <- obesity %>%
      filter(strat_category == input$strat_category) %>%
      group_by(year, strat_value) %>%
      summarize(mean_value = mean(value), .groups = "drop")

    ggplot(plot_data, aes(x = year, y = mean_value, color = strat_value)) +
      geom_line(linewidth = 1) +
      geom_point(size = 1.5) +
      labs(title = paste("Obesity Prevalence Trend by", input$strat_category, "(2011-2024)"),
           x = "Year", y = "Obesity %", color = input$strat_category) +
      theme_minimal(base_size = 14)
  })
}

shinyApp(ui, server)
