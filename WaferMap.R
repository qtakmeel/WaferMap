WaferMap <- function(x, y, z, 
                     title = "Thickness",
                     legend_name = "Thickness",
                     grid_resolution = 200,
                     show_points = TRUE,
                     colors = c("darkblue", "cyan", "yellow", "orange", "red")) {
  
  # Load required libraries
  require(ggplot2)
  require(akima)
  
  # Create data frame
  data <- data.frame(X = x, Y = y, thickness = z)
  
  # Calculate statistics
  mean_thickness <- mean(data$thickness)
  sd_thickness <- sd(data$thickness)
  range_thickness <- max(data$thickness) - min(data$thickness)
  cv <- (sd_thickness / mean_thickness) * 100
  
  # Determine wafer radius
  data$radius <- sqrt(data$X^2 + data$Y^2)
  max_radius <- max(data$radius) + 3  # Add 3mmEE
  
  # Create a fine grid for interpolation
  x_grid <- seq(-max_radius, max_radius, length.out = grid_resolution)
  y_grid <- seq(-max_radius, max_radius, length.out = grid_resolution)
  
  # Interpolate using akima
  interp_data <- interp(x = data$X, 
                        y = data$Y, 
                        z = data$thickness,
                        xo = x_grid,
                        yo = y_grid,
                        linear = FALSE,
                        extrap = FALSE)
  
  # Convert to data frame
  interp_df <- expand.grid(x = interp_data$x, y = interp_data$y)
  interp_df$thickness <- as.vector(interp_data$z)
  
  # Filter points outside the wafer circle
  interp_df$radius <- sqrt(interp_df$x^2 + interp_df$y^2)
  interp_df <- subset(interp_df, radius <= max_radius)
  
  # Create the base plot
  p <- ggplot() +
    geom_tile(data = interp_df, aes(x = x, y = y, fill = thickness))
  
  # Add measurement points if requested
  if (show_points) {
    p <- p + geom_point(data = data, aes(x = X, y = Y), 
                        size = 2, shape = 21, fill = NA, color = "black", stroke = 0.5)
  }
  
  # Complete the plot
  p <- p +
    scale_fill_gradientn(
      colors = colors,
      name = legend_name,
      na.value = "transparent"
    ) +
    coord_equal(xlim = c(-max_radius * 1.1, max_radius * 1.1), 
                ylim = c(-max_radius * 1.1, max_radius * 1.1)) +
    theme_void() +
    theme(
      legend.position = "right",
      plot.title = element_text(hjust = 0.5, size = 14, face = "bold"),
      plot.caption = element_text(hjust = 0, size = 10),
      plot.margin = margin(20, 20, 20, 20)
    ) +
    labs(
      title = title,
      caption = sprintf(
        "Mean      = %.2f\nσ %%         = %.2f%%\n±Range  = %.2f (%.2f%%)",
        mean_thickness, cv, range_thickness, (range_thickness/mean_thickness)*100
      )
    ) +
    # Add circular boundary
    annotate("path",
             x = max_radius * cos(seq(0, 2*pi, length.out = 100)),
             y = max_radius * sin(seq(0, 2*pi, length.out = 100)),
             color = "black", linewidth = 1.5)
  
  return(p)
}


# Read your data
data <- read.csv("Data.csv")

# Create the wafer map
WaferMap(x = data$X, y = data$Y, z = data$thickness)

# With custom options
#WaferMap(x = data$X, 
#         y = data$Y, 
#         z = data$thickness,
#         title = "Film Thickness Distribution",
#         legend_name = "Thickness (nm)",
#         grid_resolution = 300,  # Higher resolution for smoother map
#         show_points = FALSE)    # Hide measurement points

# With custom colors
#WaferMap(x = data$X, 
#         y = data$Y, 
#         z = data$thickness,
#         colors = c("blue", "green", "yellow", "red"))

# Save the plot
p <- WaferMap(data$X, data$Y, data$thickness)
ggsave("wafer_map.png", plot = p, width = 8, height = 7, dpi = 300)