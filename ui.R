library(shiny)

ui <- fluidPage(
  titlePanel("Elephant Locations Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
    
      selectInput("Maps", "Choose what you want to see", choices = c('Elephant map', '(placeholder)')),
      sliderInput(inputId = 'resolution', label = "Resolution (rec:1000)", min = 1, max = 1000, value = 1000),
      actionButton("run", "Run")
      sliderInput(inputId = "temp", label = "enter temperature in C:", min = 10, max = 30, value = 10),
    ),
    

  conditionalPanel(condition = "input.Maps == '(placeholder)'",
        sliderInput(inputId = "temp",
                    label = "Enter temperature in °C:",
                    min = 10, max = 30, value = 10)
      )
    ),


    mainPanel(
      plotOutput("kde_plot"),
      # verbatimTextOutput("result")
    )
  )
)
