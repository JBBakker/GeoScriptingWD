library(shiny)
library(shinyTime)
library(bslib)

ui <- fluidPage(
  theme = bs_theme(bootswatch = "yeti"),

  titlePanel("Elephant Locations Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      
      selectInput("Maps", "Choose what you want to see", choices = c('Elephant map', 'Location Predictor')),
      sliderInput(inputId = 'resolution', label = "Resolution (rec:1000)", min = 100, max = 1000, value = 1000),
      
      conditionalPanel(condition = "input.Maps == 'Location Predictor'",
        sliderInput(inputId = "temp", label = "enter temperature in C:", min = 10, max = 30, value = 10),
        timeInput(inputId = "time", label = "Enter time of day:", value = strptime("10:00", "%H:%M"), seconds = FALSE)
      ),
      actionButton("run", "Run"),
      downloadButton("exp", "Export")
    ),
    
    mainPanel(
      plotOutput("kde_plot"),
      textOutput("status")
    )
  )
)
