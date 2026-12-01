# Shared utility helpers for the GAMLSS Insurance Claims Modeling project

#' Ensure all required output directories exist.
ensure_output_dirs <- function() {
  dirs <- c(
    "outputs",
    "outputs/figures",
    "outputs/tables",
    "outputs/models"
  )
  for (d in dirs) {
    if (!dir.exists(d)) {
      dir.create(d, recursive = TRUE, showWarnings = FALSE)
    }
  }
}

#' Save a base R plot or gamlss plot to a PNG file cleanly.
#'
#' @param filepath Output PNG path.
#' @param expr Plotting expression to evaluate.
#' @param width Image width in pixels.
#' @param height Image height in pixels.
#' @param res Resolution in DPI.
save_png_plot <- function(filepath, expr, width = 1200, height = 900, res = 150) {
  png(filename = filepath, width = width, height = height, res = res)
  on.exit(dev.off(), add = TRUE)
  force(expr)
}
