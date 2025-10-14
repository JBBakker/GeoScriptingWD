library(shiny)

server <- function(input, output) {

  observeEvent(input$run, {
    # -------------------------------
    # Elephant map
    # -------------------------------
    df <- retrieveElephantsData(elephantsPointsCsv, elephantsDescriptionCsv)
    
    if (input$Maps == 'Elephant map') {
      output$kde_plot <- renderPlot({
        plot(kde, main = paste("Resolution:", input$resolution))
      })
    }
    })
  }
