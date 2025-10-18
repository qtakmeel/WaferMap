# WaferMap Function

A flexible R function for creating interpolated heatmap visualizations of semiconductor wafer measurements.

## Overview

`WaferMap()` creates publication-quality wafer maps with smooth color gradients by interpolating discrete measurement points across the wafer surface. Perfect for visualizing film thickness, resistivity, uniformity, and other spatial measurements on circular wafers.

## Installation

### Required Packages

```r
install.packages("ggplot2")
install.packages("akima")
```

### Function Installation

Simply source the function into your R session:

```r
source("WaferMap.R")
```

Or copy the function directly into your script.

## Basic Usage

```r
# Load your data
data <- read.csv("measurements.csv")

# Create a basic wafer map
WaferMap(x = data$X, y = data$Y, z = data$thickness)
```

## Function Arguments

| Argument | Type | Default | Description |
|----------|------|---------|-------------|
| `x` | numeric vector | required | X-coordinates of measurement points |
| `y` | numeric vector | required | Y-coordinates of measurement points |
| `z` | numeric vector | required | Measured values (e.g., thickness) |
| `title` | character | "Thickness" | Plot title |
| `legend_name` | character | "Thickness" | Legend title |
| `grid_resolution` | integer | 200 | Interpolation grid density (higher = smoother) |
| `show_points` | logical | TRUE | Whether to display measurement point locations |
| `colors` | character vector | c("darkblue", "cyan", "yellow", "orange", "red") | Color gradient for heatmap |

## Examples

### Basic Wafer Map

```r
data <- read.csv("Data.csv")
WaferMap(x = data$X, y = data$Y, z = data$thickness)
```

### Custom Title and Legend

```r
WaferMap(
  x = data$X, 
  y = data$Y, 
  z = data$thickness,
  title = "Film Thickness Distribution",
  legend_name = "Thickness (Å)"
)
```

### High Resolution Map Without Points

```r
WaferMap(
  x = data$X, 
  y = data$Y, 
  z = data$thickness,
  grid_resolution = 500,
  show_points = FALSE
)
```

### Custom Color Scheme

```r
# Rainbow colors
WaferMap(
  x = data$X, 
  y = data$Y, 
  z = data$thickness,
  colors = c("purple", "blue", "green", "yellow", "red")
)

# Monochromatic
WaferMap(
  x = data$X, 
  y = data$Y, 
  z = data$thickness,
  colors = c("white", "lightblue", "blue", "darkblue")
)

# Diverging (for data centered around zero)
WaferMap(
  x = data$X, 
  y = data$Y, 
  z = data$deviation,
  colors = c("blue", "white", "red")
)
```

### Save to File

```r
# Create and save the plot
p <- WaferMap(data$X, data$Y, data$thickness)
ggsave("wafer_map.png", plot = p, width = 8, height = 7, dpi = 300)

# High resolution for publications
ggsave("wafer_map_hires.png", plot = p, width = 10, height = 9, dpi = 600)

# PDF format
ggsave("wafer_map.pdf", plot = p, width = 8, height = 7)
```

## Data Format

Your input data should contain X and Y coordinates (typically in mm) and corresponding measurement values:

```
X,Y,thickness
-50,-50,24500
-50,0,24800
-50,50,24300
0,-50,24900
0,0,25100
...
```

**Requirements:**
- Coordinates should be numeric
- Data points should be distributed across the wafer surface
- The wafer radius is automatically calculated from the maximum distance from origin
- Missing values (NA) are handled automatically

## Statistics Display

The function automatically calculates and displays:
- **Mean**: Average of all measurements
- **σ %**: Coefficient of variation (standard deviation / mean × 100%)
- **±Range**: Maximum - Minimum values, with percentage of mean

## Output

The function returns a ggplot2 object that displays:
- Smooth interpolated heatmap using 2D interpolation
- Optional measurement point markers
- Circular wafer boundary
- Color-coded legend
- Statistical summary (mean, CV%, range)

## Technical Details

### Interpolation Method

The function uses the `akima::interp()` function with the following settings:
- **Method**: Akima's bivariate interpolation (smooth, suitable for irregular grids)
- **Linear**: FALSE (uses smooth interpolation)
- **Extrap**: FALSE (does not extrapolate beyond measurement points)

### Performance

- Grid resolution of 200: Fast, good for preview (~40,000 interpolated points)
- Grid resolution of 500: High quality, slower (~250,000 interpolated points)
- Increase resolution for publication-quality maps
- Decrease resolution for faster rendering during development

## Troubleshooting

### "Package 'akima' not found"
```r
install.packages("akima")
```

### "Object not found" errors
Make sure column names match exactly:
```r
# If your columns are named differently
WaferMap(x = data$x_coord, y = data$y_coord, z = data$measurement)
```

### Interpolation artifacts
- Increase `grid_resolution` for smoother gradients
- Ensure you have adequate measurement point density
- Check for outliers in your data

### Color scale issues
- Adjust the `colors` parameter to better suit your data range
- For diverging data (positive/negative), use a diverging color scheme

## License

This function is provided as-is for use in research and production environments. Feel free to modify and distribute.

## Citation

If you use this function in publications, please acknowledge it appropriately in your methods section.

## Contact

For bugs, feature requests, or questions, please open an issue on the repository.

---

**Version:** 1.0  
**Last Updated:** October 2025