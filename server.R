library(shiny)

server <- function(input, output) {

  observeEvent(input$run, {
    # -------------------------------
    # KDE Plot Section
    # -------------------------------
    df <- retrieveElephantsData(elephantsPointsCsv, elephantsDescriptionCsv)
    
    output$kde_plot <- renderPlot({
      plot(kde, main = paste("Resolution:", input$resolution))
      # title("res")
      })
    
    # -------------------------------
    # Function Output Section
    # -------------------------------
    # result <- NULL
    # if (input$func == "Func1") {
    #   result <- my_function1(input$num)
    # } else {
    #   result <- my_function2(input$num)
    # }
    
    # output$result <- renderPrint({
    #   result
    # })
    })
  }
