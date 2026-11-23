# =====================================================================
#  checks/check_against_preliminary.R -- does the new pipeline give the same
#  numbers as the preliminary analysis?
#
#  Run from scripts/:   Rscript checks/check_against_preliminary.R
#
#  WHY
#  The estimation code was moved from `preliminary analysis/` to
#  `scripts/helpers/estimation.R`, and the panel was rebuilt. Before adding
#  anything new we check that nothing changed by accident: on the SAME
#  municipalities as the preliminary analysis, the new code must return the
#  same estimates.
#
#  WHAT IT DOES
#  Keeps the 6,481 municipalities of the preliminary main sample, recomputes
#  the main quantities (see helpers/estimation.R for the symbols) and compares
#  them with the tables saved by the preliminary analysis.
#  Output: output/tables/check_reproduction.csv (largest difference per row).
#
#  Since 23 Nov 2026 the main estimates weight comparisons to the concurrent
#  municipalities (att_w() in helpers/estimation.R). The preliminary analysis
#  used plain province-fixed-effect comparisons, so this check recomputes
#  that older formula (derived_fe() below): it verifies the panel and the
#  port of the code, not the current estimand.
# =====================================================================

source("helpers/estimation.R")
derived_fe <- function(d, w = NULL) {      # the formula of the preliminary analysis
  ww <- if (is.null(w)) NULL else d[[w]]
  rT <- fast_rho(d$dT, d$conc, d$prov, ww); rY <- fast_rho(d$dY, d$conc, d$prov, ww)
  rN <- fast_rho(d$dN, d$conc, d$prov, ww); rV <- rY + rN
  tr <- d$conc == 1; wt <- if (is.null(ww)) rep(1, sum(tr)) else ww[tr]
  Y1 <- sum(wt * d$yes_pe[tr]) / sum(wt); V1 <- sum(wt * d$valid_pe[tr]) / sum(wt)
  c(pi = rT, rhoY = rY, rhoN = rN, thetaC = rY / rV, thetaA = (Y1 - rY) / (V1 - rV),
    gap = rY / rV - (Y1 - rY) / (V1 - rV))
}
root <- normalizePath("..")
S <- load_main_sample(root)

# municipalities of the preliminary main sample
old <- fread(file.path(root, "preliminary analysis", "data", "processed", "panel.csv.gz"),
             select = c("key", "balanced"))
old_keys <- unique(old[balanced == 1]$key)
B <- S$B[key %in% old_keys]; attr <- S$attr[key %in% old_keys]
cat("Municipalities: preliminary main sample", length(old_keys), "| found in the new panel", uniqueN(B$key), "\n")

# the same comparisons as the preliminary analysis
fds <- c(setNames(lapply(1:5, function(k) make_fd(B, attr, "2022", k)), paste0("2022_", 1:5)),
         list("2022_pooled" = make_fd(B, attr, "2022", 1:5),
              "2020" = make_fd(B, attr, "2020", 1, base = "2016D")))
vars <- c("pi", "rhoY", "rhoN", "thetaC", "thetaA", "gap")
cmp <- rbindlist(lapply(c("unweighted", "weighted"), function(wt) {
  prev <- fread(file.path(root, "preliminary analysis", "output", "tables",
                          if (wt == "unweighted") "iv_main.csv" else "iv_weighted.csv"))
  rbindlist(lapply(names(fds), function(this) {
    new <- derived_fe(fds[[this]], w = if (wt == "weighted") "electors" else NULL)[vars]
    pre <- unlist(prev[which(prev$id == this), vars, with = FALSE])
    data.table(id = this, weighting = wt, gap_new = new["gap"], gap_preliminary = pre["gap"],
               max_abs_diff = max(abs(new - pre)))
  }))
}))
print(cmp, digits = 6)
fwrite(cmp, file.path(root, "output", "tables", "check_reproduction.csv"))
ok <- max(cmp$max_abs_diff) < 1e-8
cat(if (ok) "\nREPRODUCED: every estimate matches the preliminary analysis (differences below 1e-8).\n"
    else "\nNOT REPRODUCED: see the differences above.\n")
if (!ok) quit(status = 1)
