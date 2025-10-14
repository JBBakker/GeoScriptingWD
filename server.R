library(shiny)
library(leaflet)

server <- function(input, output) {

  # Reactive object to hold elephant points
  #elephant_probability_map <- reactiveVal(NULL)
  elephant_heatmap <- reactiveVal(NULL)
  
  observeEvent(input$run, {
    # -------------------------------
    # Elephant map
    # -------------------------------
    df <- retrieveElephantsData(elephant_points_path, elephant_attributes_path)
    
    elephant_heatmap(df)
    
    kde <- createHeatMap(df, input$resolution)
    
    if (input$Maps == 'Elephant map') {
      output$kde_plot <- renderLeaflet({
        req(elephant_heatmap())
        
        leaflet() %>%
          addProviderTiles("CartoDB.Positron") %>%
          addRasterImage(kde_map(), colors = viridis::viridis(100), opacity = 0.7) %>%
          addLegend(pal = colorNumeric(viridis::viridis(100), values(kde_map())),
                    values = values(kde_map()),
                    title = "Density")
      })
    }    
    if (input$Maps == 'Location Predictor') {
      output$kde_plot <- renderPlot({
        plot(kde, main = paste("Resolution:", input$resolution))
      })
    }
    })
  }
