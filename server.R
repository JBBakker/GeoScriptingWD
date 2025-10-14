library(shiny)

server <- function(input, output) {

  observeEvent(input$run, {
    # -------------------------------
    # Elephant map
    # -------------------------------
    df <- retrieveElephantsData(elephant_points_path, elephant_attributes_path)
    kde <- createHeatMap(df, input$resolution)
    if (input$Maps == 'Elephant map') {
      output$kde_plot <- renderPlot({
        plot(kde, main = paste("Resolution:", input$resolution))
      })
    }    
    if (input$Maps == 'Location Predictor') {
      output$kde_plot <- renderPlot({
        plot(kde, main = paste("Resolution:", input$resolution))
      })
    }
    })
  }
