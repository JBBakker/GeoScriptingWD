library(shiny)

ui <- fluidPage(
  titlePanel("Elephant Locations Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      numericInput("num", "Enter a number:", value = 10),
      sliderInput(inputId = 'test123', label = "Test slider", min = 1, max = 50, value = 30),
      selectInput("func", "Choose a function:", choices = c("Func1", "Func2")),
      actionButton("run", "Run")
    ),
    
    mainPanel(
      plotOutput("kde_plot"),
      verbatimTextOutput("result")
    )
  )
)
