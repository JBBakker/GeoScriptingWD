library(shiny)
library(raster)

server <- function(input, output) {
  kde_reactive <- reactiveVal(NULL)

  observeEvent(input$run, {
    # -------------------------------
    # Elephant map
    # -------------------------------
    df <- retrieveElephantsData(elephant_points_path, elephant_attributes_path)
    kde <- createHeatMap(df, input$resolution)
    kde_reactive(kde)  # Save kde to reactiveVal

    output$kde_plot <- renderPlot({
      plot(kde_reactive(), main = paste("Resolution:", input$resolution))
    })
  })
  output$exp <- downloadHandler(
    filename = function() {
      paste0("exported_map_", ".tif")
    },
    content = function(file) {
      req(kde_reactive())  # ensure kde exists
      terra::writeRaster(kde_reactive(), file, filetype = "GTiff", overwrite = TRUE)
    }
  )
}