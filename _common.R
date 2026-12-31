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

# Numbers quoted from the benchmarks are read from the committed results file
# when the book is built, so the text cannot drift from the measurements.
.bench <- if (file.exists("paper/benchmarks/results.csv")) {
  utils::read.csv("paper/benchmarks/results.csv", stringsAsFactors = FALSE)
}
bench_value <- function(exp, B, n, tool, variant = "base", T = 12,
                        what = c("s", "gb")) {
  what <- match.arg(what)
  r <- .bench[.bench$exp == exp & .bench$variant == variant & .bench$B == B &
                .bench$T == T & .bench$n == n & .bench$tool == tool, ]
  if (nrow(r) != 1L || r$status != "ok") {
    stop("no single finished benchmark for ",
         paste(exp, variant, B, T, n, tool))
  }
  as.numeric(if (what == "s") r$median_s else r$peak_gb)
}
bench <- function(..., what = c("s", "gb")) {
  what <- match.arg(what)
  x <- bench_value(..., what = what)
  num <- if (x >= 10) format(round(x), big.mark = ",") else
    formatC(round(x, 1), format = "f", digits = 1)
  paste(num, if (what == "s") "s" else "GB")
}
# Time and memory in one table cell.
bench_cell <- function(...) paste0(bench(..., what = "s"), ", ", bench(..., what = "gb"))

# Alt text for an event-study plot, written from the estimates themselves.
event_study_alt <- function(fit) {
  td <- didgpu_tidy(fit)
  f <- function(k) paste(sprintf("%.2f", td$estimate[td$kind == k]), collapse = ", ")
  sprintf(paste("Event-study plot with 95%% confidence intervals.",
                "Placebo estimates, from one period before treatment back: %s.",
                "Effect estimates, from the first treated period on: %s."),
          f("placebo"), f("effect"))
}

# The operating system and processor this build ran on, for the record of
# where the numbers in the book were computed.
docs_machine <- function() {
  cpu <- switch(Sys.info()[["sysname"]],
    Darwin = tryCatch(system("sysctl -n machdep.cpu.brand_string", intern = TRUE),
                      error = function(e) NA_character_),
    Linux  = tryCatch(sub(".*: ", "", grep("^model name", readLines("/proc/cpuinfo"),
                                            value = TRUE)[1]),
                      error = function(e) NA_character_),
    NA_character_)
  os <- utils::osVersion
  if (is.na(cpu[1])) os else sprintf("%s (%s)", os, trimws(cpu[1]))
}

# A p-value written for the text.
fmt_p <- function(p) if (p < 0.001) "below 0.001" else sprintf("%.3f", p)
