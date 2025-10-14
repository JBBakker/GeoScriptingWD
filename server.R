library(shiny)

server <- function(input, output) {

  observeEvent(input$run, {
    # -------------------------------
    # KDE Plot Section
    # -------------------------------
    # Replace these with your actual functions and data
    df <- retrieveElephantsData(elephantsPointsCsv, elephantsDescriptionCsv)
    kde <- createHeatMap(df)
    
    output$kde_plot <- renderPlot({
      plot(kde)
    })
    
    # -------------------------------
    # Function Output Section
    # -------------------------------
    result <- NULL
    if (input$func == "Func1") {
      result <- my_function1(input$num)
    } else {
      result <- my_function2(input$num)
    }
    
    output$result <- renderPrint({
      result
    })
  })
}
