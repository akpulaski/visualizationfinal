#
# This is a Shiny web application. You can run the application by clicking
# the 'Run App' button above.
#
# Find out more about building applications with Shiny here:
#
#    https://shiny.posit.co/
#

library(shiny)
library(ggplot2)
library(tidyverse)
library(usmap)
#import data
data <- read.csv("~/Desktop/obesity_clean.csv")

strat.cat <- setdiff(unique(data$stratificationcategory1), "Total")
year.range <- range(data$yearstart)
# Define UI for application that draws a histogram

ui <- fluidPage(

    # Application title
    titlePanel("Adult Obesity (BRFSS, 2011 - 2024)"),

    # Sidebar with a slider input for number of bins 
    sidebarLayout(
        sidebarPanel(
            sliderInput("yearstart",
                        "Year",
                        min =year.range[1],
                        max = year.range[2],
                        value = year.range[2], 
                        step = 1, 
                        sep = ""),
            selectInput("strat.cat", "Demographic lens", 
                        choices = strat.cat, selected = "Income"), 
        ),
         
        # Show a plot of the generated distribution
        mainPanel(
           tabsetPanel(
             tabPanel("Map", plotOutput("mapPlot")),
             tabPanel("Trend Over Time", plotOutput("trendPlot")), 
             tabPanel("Demographic Breakdown", plotOutput("breakdownPlot")), 
             tabPanel("Disparity Over Time", plotOutput('timePlot'))
           )
        )
    )
)

# Define server logic required to draw a histogram
server <- function(input, output,session) {
  
  output$mapPlot <- renderPlot(({
    plot.data <- data %>% 
      filter(stratificationcategory1 == "Total", 
             yearstart == input$yearstart) %>%
      select(state = locationdesc, data_value)
    
    plot_usmap(data = plot.data, values = "data_value", 
               regions = "state") + 
      scale_fill_continuous(low = "green", high = "red", 
                            name = "Obesity Percentage") + 
      labs(title = paste("Obesity Prevalence by State", input$yearstart))
  }))
  
  output$trendPlot <- renderPlot(({
    plot.data <- data %>%
      filter(stratificationcategory1 == "Total") %>%
      group_by(yearstart) %>%
      summarise(mean = mean(data_value))
    
    ggplot(plot.data, aes(x = yearstart, y = mean)) +
      geom_line(color = "red", linewidth = 1) + 
      geom_point(color = "red", size = 2) + 
      labs(title = "National Average Obesity Prevalence Over Time", 
           x = "Year", 
           y = "Obesity Percentage")
  }))
  
  output$breakdownPlot <- renderPlot(({
    plot.data <- data %>% 
      filter(stratificationcategory1 == input$strat.cat, 
             yearstart == input$yearstart) %>%
      group_by(stratification1) %>%
      summarize(mean = mean(data_value)) %>%
      arrange(mean)
    
    ggplot(plot.data, aes(x = reorder(stratification1, mean),
                          y = mean)) + 
      geom_col(fill = "steelblue") + 
      labs(title = paste("Obesity by ", input$strat.cat, " - ", 
                        input$yearstart), 
           x = NULL, 
           y = "Obesity Percentage")
  }))
  
  output$timePlot <- renderPlot(({
    plot.data <- data %>%
      filter(stratificationcategory1 == input$strat.cat) %>%
      group_by(yearstart, stratification1) %>%
      summarize(mean = mean(data_value), .groups = "drop")
    
    ggplot(plot.data, aes(x = yearstart, y = mean, color = stratification1)) +
      geom_line(linewidth = 1) + 
      geom_point(size = 2) + 
      labs(title = paste("Obesity Trends by ", input$strat.cat, "(2011-2024)"), 
           x = "Year", 
           y = "Obesity Percentage", 
           color = input$strat.cat)
  }))
}

# Run the application 
shinyApp(ui = ui, server = server)
