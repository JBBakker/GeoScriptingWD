server <- function(input, output) {
  kde_reactive <- reactiveVal(NULL)
  timetemp_elephant_loc <- reactiveVal(NULL)
  
  # Event: User clicked run button
  observeEvent(input$run, {
    
    # Using the model
    if (input$Maps == "Location Predictor") {
      timetemp_elephant_loc <- create_elephant_raster(
        model = final_model,
        covariate_df = covariate_df,   # dataframe with x, y, and covariate columns (excluding sliders)
        temp = input$temp,
        time = input$time,
        output_path = "elephant_heatmap_dashboard.tif"
        )
  
      timetemp_elephant_loc(timetemp_elephant_loc)  # Save timetemp_elephant_loc to reactiveVal
      output$kde_plot <- renderPlot({
      plot(timetemp_elephant_loc(), main = paste("Resolution:", input$resolution))
      })
    }
    
    # Elephant map
    if (input$Maps == "Elephant map") {
      df <- retrieveElephantsData(elephant_points_path, elephant_attributes_path)
      kde <- createHeatMap(df, input$resolution)
      output$kde_plot <- renderPlot({
        plot(kde_reactive(), main = paste("Resolution:", input$resolution))
      kde_reactive(kde)  # Save kde to reactiveVal
      })
    }
  })
  
  output$exp <- downloadHandler(
    filename = function() {
      paste0("exported_map_", ".tif")
    },
    content = function(file) {
      req(kde_reactive())  # ensure kde exists
      terra::writeRaster(kde_reactive(), file, filetype = "GTiff", overwrite = TRUE)
  })}