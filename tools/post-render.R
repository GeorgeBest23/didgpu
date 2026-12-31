# Quarto post-render step (see _quarto.yml): write docs/llms.txt, a plain
# index of the book's pages for AI tools (llmstxt.org). Quarto's own llms-txt
# option covers websites, not books (checked with Quarto 1.10.19). Base R only.
out <- Sys.getenv("QUARTO_PROJECT_OUTPUT_DIR", "docs")
if (file.exists(file.path(out, "index.html"))) {
  y <- readLines("_quarto.yml", warn = FALSE)
  pages <- sub("^\\s*-\\s*", "", grep("^\\s*-\\s*(index|chapters/|reference/).*\\.qmd\\s*$", y, value = TRUE))
  base <- "https://didgpu.joshuadammons.com/"
  title_of <- function(f) {
    l <- readLines(f, warn = FALSE, n = 10)
    t <- sub('^title:\\s*"?(.*?)"?\\s*$', "\\1", grep("^title:", l, value = TRUE)[1])
    if (is.na(t)) sub("\\.qmd$", "", basename(f)) else gsub("`", "", t)
  }
  lines <- c("# didgpu", "",
             "> R package for difference-in-differences: six published estimators behind one interface, checked against their reference packages.",
             "", "## Pages", "",
             sprintf("- [%s](%s%s)", vapply(pages, title_of, ""), base, sub("\\.qmd$", ".html", pages)))
  writeLines(lines, file.path(out, "llms.txt"))
  message("post-render: wrote ", file.path(out, "llms.txt"))
}

# Quarto's code-link step sometimes moves the code out of a chapter title in
# the sidebar, leaving an empty <code> inside the link and a stray linked copy
# after it. Put the name back inside the link.
if (dir.exists(out)) {
  broken <- '<code></code></span></span></a><code><a href="[^"]*"[^>]*>([^<]*)</a></code>'
  for (f in list.files(out, "\\.html$", recursive = TRUE, full.names = TRUE)) {
    h <- readLines(f, warn = FALSE)
    if (any(grepl(broken, h, perl = TRUE))) {
      writeLines(gsub(broken, "<code>\\1</code></span></span></a>", h, perl = TRUE), f)
    }
  }
}
