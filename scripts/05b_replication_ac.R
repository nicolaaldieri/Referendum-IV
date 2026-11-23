# =====================================================================
#  05b_replication_ac.R -- replication of the closest paper, and why our
#  2020 estimate differs from theirs
#
#  Run from scripts/ after 02_build_panel.R:   Rscript 05b_replication_ac.R   (about 2 minutes)
#
#  THE PAPER
#  Armillei, F. and Cavallotti, E. (2021), "Concurrent elections and voting
#  behaviour: evidence from an Italian referendum", BAFFI CAREFIN Working
#  Paper No. 164 (August 2021), Bocconi University. They study the September 2020
#  constitutional referendum and compare, in that single year, municipalities
#  that voted for mayor the same day with the others, holding constant some
#  characteristics ("controls") and the region. Their Table 2: turnout +24.25
#  points, YES share -0.96 points.
#
#  WHY WE REPLICATE IT
#  A lower YES share where a mayor was elected means that the extra voters
#  were less favourable to YES than regular voters: a gap of about -3 points
#  in a referendum WITHOUT a quorum. Our own estimate for 2020 is about zero.
#  If they were right, part of our 2022 gap might have nothing to do with the
#  quorum. So we need to understand the difference.
#
#  WHAT THIS SCRIPT DOES, IN PLAIN WORDS
#   1. REPLICATION. Their regression on our data, all of Italy.
#   2. PLACEBO. The same regression, but with the results of December 2016 and
#      March 2026 as outcomes: two constitutional referendums in which none of
#      these municipalities had a mayoral election. The 2020 mayoral election
#      cannot have caused anything in 2016. If their regression "finds" an
#      effect there, it is picking up differences between municipalities that
#      exist anyway, and the same differences contaminate the 2020 estimate.
#   3. BRIDGE. From their specification to ours in small steps: add the
#      December 2016 results as controls; then compare each municipality with
#      itself (first difference); then compare within province. We follow the
#      YES-share effect and the implied complier gap at each step.
#
#  Their second design (a comparison across regional borders for REGIONAL
#  elections) is a different treatment and is not replicated here.
#
#  INPUT : data/processed/panel.csv.gz
#  OUTPUT: output/tables/replication_ac_table2.csv   part 1 (ours next to theirs)
#          output/tables/replication_ac_placebo.csv  part 2
#          output/tables/replication_ac_bridge.csv   part 3
# =====================================================================

source("helpers/estimation.R")
set.seed(20261104)
R_BOOT <- 499

root <- normalizePath("..")
tabs <- file.path(root, "output", "tables")
pan <- fread(file.path(root, "data", "processed", "panel.csv.gz"), colClasses = list(character = "istat"))
pp <- function(x, d = 2) formatC(100 * x, format = "f", digits = d)

# ---------------------------------------------------------------------
# The data: one row per municipality, September 2020, all regions
# ---------------------------------------------------------------------
out <- function(r, suffix) {            # outcomes of referendum r, with a suffix in the names
  x <- pan[ref_id == r, .(key, turnout, yes_share, blank_sh = blank / voters, null_sh = invalid / voters,
                          yes_pe, valid_pe)]
  setnames(x, names(x)[-1], paste0(names(x)[-1], suffix)); x
}
x <- pan[ref_id == "2020", .(key, region = rk22, prov, ordinary, D = concurrent, v2015,
                             turnout, yes_share, blank_sh = blank / voters, null_sh = invalid / voters,
                             yes_pe, valid_pe, electors,
                             pop = pop2020 / 1000, dens = pop2020 / area_km2, altitude,
                             turnout19, sh19_lega, sh19_m5s, sh19_pd, sh19_fdi, sh19_fi, sh19_piu_europa)]
x <- merge(merge(x, out("2016D", "_16"), by = "key", all.x = TRUE), out("2026", "_26"), by = "key", all.x = TRUE)
# "anticipated elections": the council did not complete its term. We can tell only in
# ordinary-statute regions (voted in September 2020 without having voted in May 2015).
x[, early := as.integer(D == 1 & ordinary == 1 & v2015 == 0)]
cat("Municipalities:", nrow(x), "| with a mayoral election on 20-21 Sept 2020:", sum(x$D),
    "(Armillei and Cavallotti: 7,903 and 962)\n")

# their controls: population, density, altitude; turnout and six party shares at the
# 2019 European elections; early elections; region fixed effects
ctrl <- "pop + dens + altitude + turnout19 + sh19_lega + sh19_m5s + sh19_pd + sh19_fdi + sh19_fi + sh19_piu_europa + early"
reg <- function(y, data, rhs = ctrl, fe = "region") {
  m <- feols(as.formula(sprintf("%s ~ D + %s | %s", y, rhs, fe)), data, vcov = "hetero")
  data.table(est = coef(m)["D"], se = se(m)["D"], n = nobs(m))
}

# =====================================================================
# 1. Replication of their Table 2
# =====================================================================
theirs <- data.table(outcome = c("turnout", "blank_sh", "null_sh", "yes_share"),
                     label = c("Turnout", "Blank ballots, % of voters", "Invalid ballots, % of voters", "YES, % of valid votes"),
                     ac_est = c(24.25, 1.990, 0.304, -0.964) / 100, ac_se = c(0.529, 0.0828, 0.0276, 0.219) / 100)
t2 <- rbindlist(lapply(seq_len(nrow(theirs)), function(i) {
  a <- reg(theirs$outcome[i], x); o <- reg(theirs$outcome[i], x[ordinary == 1])
  data.table(theirs[i], ours_all = a$est, ours_all_se = a$se, n_all = a$n,
             ours_ordinary = o$est, ours_ordinary_se = o$se, n_ordinary = o$n)
}))
fwrite(t2, file.path(tabs, "replication_ac_table2.csv"))
cat("\n1. Their Table 2 on our data (percentage points; standard errors in brackets)\n")
print(t2[, .(label, `Armillei & Cavallotti` = sprintf("%s (%s)", pp(ac_est), pp(ac_se)),
             `ours, all Italy` = sprintf("%s (%s)", pp(ours_all), pp(ours_all_se)),
             `ours, ordinary-statute` = sprintf("%s (%s)", pp(ours_ordinary), pp(ours_ordinary_se)))])

# =====================================================================
# 2. Placebo: the same regression on referendums without a mayoral election
# =====================================================================
plc <- rbindlist(lapply(c("_16", "_26"), function(s) rbindlist(lapply(c("turnout", "yes_share"), function(v) {
  a <- reg(paste0(v, s), x); o <- reg(paste0(v, s), x[ordinary == 1])
  data.table(referendum = if (s == "_16") "December 2016" else "March 2026", outcome = v,
             all = a$est, all_se = a$se, ordinary = o$est, ordinary_se = o$se)
}))))
fwrite(plc, file.path(tabs, "replication_ac_placebo.csv"))
cat("\n2. Placebo: 'effect' of the September 2020 mayoral election on other referendums\n")
print(plc[, .(referendum, outcome, `all Italy` = sprintf("%s (%s)", pp(all), pp(all_se)),
              `ordinary-statute` = sprintf("%s (%s)", pp(ordinary), pp(ordinary_se)))])

# =====================================================================
# 3. Bridge from their specification to ours
# =====================================================================
# For each specification we report the effect on turnout and on the YES share,
# and the implied gap between compliers and regular voters, computed as in the
# rest of the project from the effects on YES votes and valid votes per elector.
#   a. their specification (one year, controls, region fixed effects)
#   b. + December 2016 turnout and YES share as controls
#   c. first difference (September 2020 minus December 2016), region fixed effects
#   d. first difference, province fixed effects: our main specification
x[, `:=`(d_turnout = turnout - turnout_16, d_yes_share = yes_share - yes_share_16,
         d_yes_pe = yes_pe - yes_pe_16, d_valid_pe = valid_pe - valid_pe_16)]
specs <- list(
  a = list(label = "a. Their specification", pre = "", rhs = ctrl, fe = "region"),
  b = list(label = "b. + December 2016 results as controls", pre = "",
           rhs = paste(ctrl, "+ turnout_16 + yes_share_16"), fe = "region"),
  c = list(label = "c. First difference, region fixed effects", pre = "d_", rhs = "1", fe = "region"),
  d = list(label = "d. First difference, province fixed effects (ours)", pre = "d_", rhs = "1", fe = "prov"))
gap_of <- function(data, s) {          # implied complier and regular-voter YES shares
  bY <- reg(paste0(s$pre, "yes_pe"), data, s$rhs, s$fe)$est
  bV <- reg(paste0(s$pre, "valid_pe"), data, s$rhs, s$fe)$est
  tr <- data$D == 1
  c(thetaC = bY / bV, thetaA = (mean(data$yes_pe[tr]) - bY) / (mean(data$valid_pe[tr]) - bV),
    gap = bY / bV - (mean(data$yes_pe[tr]) - bY) / (mean(data$valid_pe[tr]) - bV))
}
bridge <- rbindlist(lapply(c("All Italy", "Ordinary-statute regions"), function(smp) {
  dat <- if (smp == "All Italy") x else x[ordinary == 1]
  # keep the municipalities usable in every step, so that the steps are comparable
  dat <- dat[complete.cases(dat[, .(pop, dens, altitude, turnout19, sh19_lega, yes_share, turnout_16, yes_share_16)])]
  rbindlist(lapply(specs, function(s) {
    tu <- reg(paste0(s$pre, "turnout"), dat, s$rhs, s$fe); ys <- reg(paste0(s$pre, "yes_share"), dat, s$rhs, s$fe)
    g <- gap_of(dat, s)
    bt <- replicate(R_BOOT, gap_of(dat[sample(.N, .N, replace = TRUE)], s)["gap"])
    data.table(sample = smp, specification = s$label, n = tu$n, concurrent = sum(dat$D),
               turnout = tu$est, turnout_se = tu$se, yes_share = ys$est, yes_share_se = ys$se,
               complier_yes = g["thetaC"], regular_yes = g["thetaA"], gap = g["gap"], gap_se = sd(bt))
  }))
}))
fwrite(bridge, file.path(tabs, "replication_ac_bridge.csv"))
cat("\n3. From their specification to ours (percentage points)\n")
print(bridge[, .(sample, specification, n, concurrent, turnout = sprintf("%s (%s)", pp(turnout), pp(turnout_se)),
                 `YES share` = sprintf("%s (%s)", pp(yes_share), pp(yes_share_se)),
                 `complier YES` = pp(complier_yes, 1), `regular YES` = pp(regular_yes, 1),
                 gap = sprintf("%s (%s)", pp(gap, 1), pp(gap_se, 1)))])
cat("\nDone: tables in output/tables/\n")
