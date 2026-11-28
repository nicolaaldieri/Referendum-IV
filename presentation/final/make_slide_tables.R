# =====================================================================
#  make_slide_tables.R -- the tables of the final presentation that are not
#  already written by paper/report/make_tables.R, read straight from
#  output/tables/ so that no number is typed by hand.
#
#  Run from presentation/final/:   Rscript make_slide_tables.R
#
#  OUTPUT (tables/):
#   main_slide.tex     first stage, reduced forms, 2SLS, regular voters, gap and OLS
#                      for June 2022 and September 2020 (the main results slide)
#   universal_q1.tex   the national scenario for question 1 under every check (appendix)
# =====================================================================
suppressPackageStartupMessages(library(data.table))
src <- normalizePath(file.path("..", "..", "output", "tables"))
out <- "tables"; dir.create(out, showWarnings = FALSE)
rd  <- function(f) fread(file.path(src, f))
mn  <- function(s) gsub("-", "\\textminus{}", s, fixed = TRUE)
p   <- function(x, d = 1) mn(formatC(100 * x, format = "f", digits = d))
ps  <- function(x, d = 1) paste0("(", p(x, d), ")")
sg  <- function(x, d = 1) ifelse(x > 0, paste0("+", p(x, d)), p(x, d))
big <- function(x) formatC(round(x), format = "d", big.mark = ",")
pr  <- function(x) ifelse(x >= 0.995, "$>$0.99", ifelse(x < 0.005, "$<$0.01", formatC(x, format = "f", digits = 2)))
row <- function(...) paste0(paste(c(...), collapse = " & "), " \\\\")

# ---------------------------------------------------------------------
# main_slide.tex
# ---------------------------------------------------------------------
me  <- rd("main_estimates.csv")[id %in% c("2022_pooled", "2020")]
ols <- rd("ols_vs_iv.csv")[id %in% c("2022_pooled", "2020")]
cols <- list(c("2022_pooled", "weighted"), c("2022_pooled", "unweighted"),
             c("2020", "weighted"), c("2020", "unweighted"))
g <- function(f) sapply(cols, function(k) f(me[id == k[1] & weighting == k[2]]))
go <- function(f) sapply(cols, function(k) f(ols[id == k[1] & weighting == k[2]]))
rho_b <- function(r) r$pi - r$rhoY - r$rhoN   # blank and invalid: the rest of the first stage
body <- c(
  "\\multicolumn{5}{@{}l}{\\textit{First stage: extra referendum voters per 100 electors}} \\\\",
  row("\\quad Complier share $\\pi$", g(function(r) paste(p(r$pi), ps(r$pi_se)))),
  row("\\quad First-stage $F$ (robust)", g(function(r) big(r$F))),
  "\\addlinespace\\multicolumn{5}{@{}l}{\\textit{Reduced forms: extra votes per 100 electors}} \\\\",
  row("\\quad YES $\\rho_Y$", g(function(r) paste(p(r$rhoY), ps(r$rhoY_se)))),
  row("\\quad NO $\\rho_N$", g(function(r) paste(p(r$rhoN), ps(r$rhoN_se)))),
  row("\\quad Blank or invalid $\\rho_B$", g(function(r) p(rho_b(r)))),
  "\\addlinespace\\multicolumn{5}{@{}l}{\\textit{YES share of valid votes (\\%)}} \\\\",
  row("\\quad Compliers $\\theta_C=\\rho_Y/(\\rho_Y+\\rho_N)$ (2SLS)", g(function(r) paste(p(r$thetaC), ps(r$thetaC_se)))),
  row("\\quad Regular voters $\\theta_A$", g(function(r) paste(p(r$thetaA), ps(r$thetaA_se)))),
  row("\\quad \\textbf{Gap} $\\theta_C-\\theta_A$ (points)", g(function(r) paste0("\\textbf{", sg(r$gap), "} ", ps(r$gap_se)))),
  row("\\quad\\quad 95\\% interval", g(function(r) sprintf("[%s, %s]", p(r$gap_lo), p(r$gap_hi)))),
  "\\addlinespace",
  row("\\quad OLS, not instrumented: YES per extra valid vote", go(function(r) paste(p(r$ols_same), ps(r$ols_same_se))))
)
writeLines(c("\\begin{tabular}{@{}lrrrr@{}}", "\\toprule",
             "& \\multicolumn{2}{c}{June 2022 (quorum)} & \\multicolumn{2}{c}{September 2020 (no quorum)} \\\\",
             "\\cmidrule(lr){2-3}\\cmidrule(l){4-5}",
             row("", "\\textbf{Elector-weighted}", "Unweighted", "Elector-weighted", "Unweighted"),
             "\\midrule", body, "\\bottomrule", "\\end{tabular}"), file.path(out, "main_slide.tex"))

# ---------------------------------------------------------------------
# universal_q1.tex (as in the TA-meeting slides)
# ---------------------------------------------------------------------
uc <- rd("h4_universal_concurrency.csv")
vord <- c("main", "noprov", "cap", "cells", "special", "april2016", "april2016_noprov", "dateadj")
short <- c(main = "Main model", noprov = "(a) No province effects",
           cap = "(b) Cities over 30,000 capped at their own mayoral turnout",
           cells = "(c) No model: average effects by area and size",
           special = "(d) Special-statute regions left unchanged",
           april2016 = "(e) April 2016 turnout as predictor",
           april2016_noprov = "(e') April 2016 turnout, no province effects",
           dateadj = "(f) Mayoral turnout adjusted for its election day")
c1 <- uc[q == 1 & variant %in% vord][order(match(variant, vord))]
stopifnot(nrow(c1) == length(vord))
body <- c1[, row(short[variant], sprintf("%s [%s, %s]", p(turnout), p(turnout_lo), p(turnout_hi)),
                 pr(p_quorum), p(turnout_dec), p(yes_dec_no)), by = variant]$V1
writeLines(c("\\begin{tabular}{@{}lrrrr@{}}", "\\toprule",
             row("Version (question 1)", "Turnout [95\\% int.]", "P(quorum)", "Turnout, decliners vote", "YES, decliners all NO"),
             "\\midrule", body, "\\bottomrule", "\\end{tabular}"), file.path(out, "universal_q1.tex"))
cat("Slide tables written to presentation/final/tables/\n")
