# =====================================================================
#  helpers/plot_style.R -- one look for every figure
#
#  Load with:  source("helpers/plot_style.R")   (from scripts/)
#
#  All figures use the same colours, fonts and line weights, so the paper and
#  the slides look like one piece of work. Change something here and every
#  figure changes with it.
#
#  Rules we follow
#   - Colour is never the only way to tell two series apart: they also differ
#     in point shape, and are labelled.
#   - Text is always dark grey or black, never in a series colour.
#   - Grid lines are thin, solid and pale; the data are what stands out.
#   - One vertical axis per panel.
# =====================================================================

suppressPackageStartupMessages({
  library(ggplot2)     # figures
  library(patchwork)   # several panels side by side
})

# Series colours: blue, orange, green, taken in this fixed order. The three are
# distinguishable under the common forms of colour blindness.
col_blue   <- "#2a78d6"
col_orange <- "#eb6834"
col_green  <- "#1baf7a"
col_grey   <- "#c9c8c0"   # for "the rest" (e.g. electors who stayed away)
# Text and lines
ink        <- "#0b0b0b"   # titles and values
ink_soft   <- "#52514e"   # axis text, notes
rule_zero  <- "#8a8984"   # the zero line
rule_grid  <- "#ececea"   # grid lines

theme_paper <- function(base_size = 9) {
  theme_minimal(base_size = base_size) +
    theme(text = element_text(colour = ink),
          plot.title = element_text(face = "bold", size = base_size, margin = margin(b = 4)),
          plot.title.position = "plot",
          strip.text = element_text(face = "bold", hjust = 0, size = base_size),
          axis.text = element_text(colour = ink_soft),
          axis.title = element_text(colour = ink_soft, size = base_size - 0.5),
          panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(),
          panel.grid.major.y = element_line(colour = rule_grid, linewidth = 0.3),
          legend.position = "bottom", legend.title = element_blank(),
          legend.text = element_text(colour = ink_soft),
          legend.key.height = unit(10, "pt"), legend.margin = margin(t = 0),
          plot.margin = margin(6, 8, 4, 6))
}
theme_set(theme_paper())

# A PDF stores the moment it was created, so the same figure saved twice gives two
# different files and Git reports a change where there is none. fix_pdf_date()
# overwrites that time stamp with a fixed one; nothing visible changes.
fix_pdf_date <- function(f) {
  b <- readBin(f, "raw", file.size(f))
  for (tag in c("/CreationDate (D:", "/ModDate (D:")) {
    pos <- grepRaw(tag, b, fixed = TRUE)
    if (length(pos)) { i <- pos + nchar(tag); b[i:(i + 13)] <- charToRaw("20260101000000") }
  }
  writeBin(b, f)
}

# Save a figure twice: PDF for the paper, PNG for slides and for viewing on GitHub.
save_fig <- function(plot, name, width = 7, height = 3.1, dir = file.path(normalizePath(".."), "output", "figures")) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  ggsave(file.path(dir, paste0(name, ".pdf")), plot, width = width, height = height)
  fix_pdf_date(file.path(dir, paste0(name, ".pdf")))
  ggsave(file.path(dir, paste0(name, ".png")), plot, width = width, height = height, dpi = 200, bg = "white")
  invisible(plot)
}

# Short labels for the referendums, in time order
ref_levels <- c("2011", "2016A", "2016D", "2020", "2022", "2025", "2026")
ref_short  <- c("2011" = "Jun 2011", "2016A" = "Apr 2016", "2016D" = "Dec 2016", "2020" = "Sep 2020",
                "2022" = "Jun 2022", "2025" = "Jun 2025", "2026" = "Mar 2026")
