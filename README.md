# Elephant Location Prediction

## Objective
This project aims to model elephant presence based on environmental covariates, visualizing the results in an interactive dashboard.

## Methods

### Data Sources
All data used in this project belongs to the Welgevonden Game Reserve, and shared with Wageningen University for education purposes only.

* Elephant tracking data: 10 African elephants in the reserve from 2018-2021, with temporal resolution mainly between 30 and 10 minutes
* Additional Elephant metadata: Includes the tag, sex, and name of all elephants
* Weather data: Captured near the main gate (-24.203323°, 27.903202°), with 3 minute time intervals between 01-01-2018 and 01-01-2020.
* GIS Layers:
    + Human Settlements: 2 vector layers depicting staff accommodations and lodges.
    + Roads: A vector layer showing the roads on the reserve.
    + Elevation (DEM): A raster DEM layer of the elevation of the reserve.
    + Reserve Area: Boundary shapefile of the reserve.

### Data Summary
* Number of rows and columns
* Key variables: Latitude, Longitude, Temperature, Time, NDVI, etc.

### Data Preprocessing
- Cleaning and transformation steps
- Adding derived variables for modeling

### Modeling Approach
- Forward stepwise logistic regression to predict elephant presence
- Covariates included in the final model
- Probability predictions converted to raster grids
- Kernel Density Estimate (KDE) maps generated from point data

### Tools & Packages
- R packages: `sf`, `terra`, `shiny`, `dplyr`, `ggplot2`, `leaflet`, etc.

## Results
- Summary of model performance (accuracy, p-values, etc.)
- Example outputs: plots, raster maps
- Screenshots of the interactive dashboard (optional)

## Dashboard
- Allows users to:
  - View KDE heatmaps of elephant locations
  - Adjust environmental conditions such as temperature and time
  - Update raster resolution
- Outputs an interactive Leaflet map showing either KDE or predicted probability of elephant presence

## Repository Overview / File Structure
