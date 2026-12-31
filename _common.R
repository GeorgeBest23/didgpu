# Shared setup for the executed chapters of the docs book: printing options,
# figure size, and one plot style for every figure. The styling is applied when
# the book is built; the plots that didgpu returns are not changed.
options(digits = 4, width = 80)
suppressPackageStartupMessages(library(didgpu))
# fect loads GGally, which warns about a clash between two of its own imports
# (S7 and rlang); load it quietly here so that notice does not reach the log.
invisible(suppressWarnings(requireNamespace("GGally", quietly = TRUE)))
knitr::opts_chunk$set(fig.width = 7, fig.height = 4.2, dpi = 150,
                      fig.align = "center", out.width = "100%")
if (requireNamespace("ggplot2", quietly = TRUE)) {
  .didgpu_docs_theme <- ggplot2::theme(
    text = ggplot2::element_text(size = 12, colour = "#1f2328"),
    plot.title = ggplot2::element_blank(),
    axis.text = ggplot2::element_text(colour = "#59636e"),
    panel.grid.minor = ggplot2::element_blank(),
    panel.grid.major = ggplot2::element_line(colour = "#e6e9ec", linewidth = 0.4),
    plot.background = ggplot2::element_rect(fill = "#ffffff", colour = NA),
    panel.background = ggplot2::element_rect(fill = "#ffffff", colour = NA)
  )
  registerS3method("knit_print", "ggplot", function(x, ...) {
    print(x + .didgpu_docs_theme)
    invisible()
  }, envir = asNamespace("knitr"))
}
