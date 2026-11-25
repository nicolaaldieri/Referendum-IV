# =====================================================================
#  05_robustness.R -- do the main results survive other reasonable choices?
#
#  Run from scripts/ after 02_build_panel.R:   Rscript 05_robustness.R   (about 8 minutes)
#
#  WHAT THIS SCRIPT DOES, IN PLAIN WORDS
#  The main results (04_main.R) rest on choices we made: which earlier
#  referendum to compare with, which municipalities to keep, how to compute
#  uncertainty. A result is credible only if it does not hinge on them. This
#  script redoes the estimates under other reasonable choices and looks at
#  them from several angles.
#
#   1. OTHER SPECIFICATIONS for the 2022 and the 2020 gap: other baseline
#      referendums, other fixed effects, standard errors clustered by
#      province, only municipalities on their regular five-year calendar, an
#      instrument based on the calendar alone, no mergers, small towns only,
#      Sardinia added, pre-treatment covariates held fixed, and (2022) the
#      pooled outcome without question 1, the one about mayors.
#   2. SENSITIVITY TO PRE-EXISTING DIFFERENCES. The event study (03) showed
#      that, in referendums with no mayoral election, the 2022 group differs
#      from the others by up to one or two points (YES share, elector-weighted).
#      Here we ask: if a difference of that size were hidden inside the June
#      2022 comparison too, how much would the gap change? For the March 2026
#      differences, the largest, also a bootstrap interval.
#   3. DIFFERENCES ACROSS GROUPS: by size, area, party strength, education,
#      type of mayoral race (including races with a single candidate, where
#      there is less of a contest that could sway referendum votes; a sole
#      candidate can still campaign, so this weakens, not removes, the worry),
#      and how much the mayoral election out-draws the European election of
#      2019 in the same municipality (different elections, different voters).
#   4. WHO DECLINES THE BALLOT: which municipalities have more ballot refusal.
#   5. OTHER QUORUM REFERENDUMS: the same complier estimates for June 2009 and
#      June 2025, where the local elections were runoffs.
#
#  Symbols (pi, thetaC, thetaA, gap) are explained in helpers/estimation.R.
#  The "Main specification" rows are read from 04_main.R's output
#  (main_estimates.csv), so the main estimate and its bootstrap standard
#  error are the same numbers everywhere: run 04_main.R first.
#
#  INPUT : data/processed/panel.csv.gz, output/tables/main_estimates.csv
#  OUTPUT: output/tables/robustness_2022.csv, robustness_2020.csv   (part 1)
#          output/tables/sensitivity_pretests.csv                   (part 2)
#          output/tables/sensitivity_march2026_interval.csv         (part 2)
#          output/tables/heterogeneity_2022.csv                     (part 3)
#          output/tables/mayoral_vs_european_turnout.csv            (part 3)
#          output/tables/who_declines_2022.csv                      (part 4)
#          output/tables/ballot_refusal_by_electors_abroad.csv      (part 4)
#          output/tables/other_quorum_referendums.csv               (part 5)
#          output/figures/figS_robustness.(pdf|png)
#          output/figures/figS_heterogeneity.(pdf|png)
# =====================================================================

source("helpers/estimation.R")
source("helpers/plot_style.R")
set.seed(20261104)
R_ROB <- 499      # bootstrap samples per row (fewer than in 04: there are many rows)
R_HET <- 299      # for subgroups

root <- normalizePath("..")
tabs <- file.path(root, "output", "tables")
S <- load_main_sample(root); pan <- S$pan; B <- S$B; attr <- S$attr
pp <- function(x, d = 1) formatC(100 * x, format = "f", digits = d)
# Rows added after the second review (25 Nov 2026) draw their bootstrap samples
# from their own seed and then put the random-number stream back where it was,
# so every row that existed before keeps exactly the same numbers.
with_seed <- function(seed, expr) {
  old <- get(".Random.seed", envir = globalenv())
  on.exit(assign(".Random.seed", old, envir = globalenv()))
  set.seed(seed)
  expr
}

# run one specification twice: every municipality counts the same, every elector counts the same
both <- function(d, spec, R = R_ROB, ...) {
  cat("  ", spec, "\n")
  rbind(data.table(spec = spec, weighting = "unweighted", est(d, R = R, ...)),
        data.table(spec = spec, weighting = "weighted",   est(d, w = "electors", R = R, ...)))
}
show <- function(x) print(x[, .(spec, weighting, n, concurrent = n_treated, turnout = pp(pi),
                                `complier YES` = pp(thetaC), `regular YES` = pp(thetaA),
                                gap = sprintf("%s (%s)", pp(gap), pp(gap_se)))])
# the main specification, exactly as estimated in 04_main.R (999 bootstrap samples)
main04 <- fread(file.path(tabs, "main_estimates.csv"))
from04 <- function(id_main) {
  m <- main04[id == id_main][order(match(weighting, c("unweighted", "weighted")))]
  cbind(data.table(spec = "Main specification"), m[, !"id"])
}

# =====================================================================
# 1. Other specifications
# =====================================================================
# ---- June 2022 (five questions pooled; baseline April 2016 unless stated) ----
d22 <- make_fd(B, attr, "2022", 1:5)
d22[, pxs := paste(prov, sizebin)]                      # province x size class
# Pre-treatment characteristics, to let municipalities that differ in them
# follow different trends (asked by the TA, 24 Nov 2026): concurrent and other
# municipalities are compared "holding these fixed". Size and density in logs.
add_covs <- function(d) d[, `:=`(loge = log(e16), ldens = log(density),
                                 linc21 = log(income2021), linc19 = log(income2019))]
add_covs(d22)
covs22 <- c("loge", "ldens", "altitude", "linc21", "sh_tertiary", "sh65_2022", "sh1834_2022",
            "sh18_m5s", "sh18_lega", "sh18_pd", "sh18_fi", "sh18_fdi")
covs20 <- c("loge", "ldens", "altitude", "linc19", "sh_tertiary", "sh65_2020", "sh1834_2020",
            "sh18_m5s", "sh18_lega", "sh18_pd", "sh18_fi", "sh18_fdi")
complete <- function(d, x) d[complete.cases(d[, x, with = FALSE])]
# Sardinia is the only special-statute region whose 2022 municipal elections are in
# the Ministry's files
S2 <- load_main_sample(root, extra = "SARDEGNA")
d22s <- make_fd(S2$B, S2$attr, "2022", 1:5)
cat("\nRobustness, June 2022\n")
rob22 <- rbind(
  from04("2022_pooled"),
  both(d22, "Standard errors clustered by province", cl = "prov"),
  both(make_fd(B, attr, "2022", 1:5, base = c("2016A", "2025")), "Baseline: April 2016 and June 2025"),
  both(make_fd(B, attr, "2022", 1:5, base = c("2011", "2016A"))[!is.na(dT)], "Baseline: June 2011 and April 2016"),
  both(d22, "No fixed effects", fe = NULL),
  both(d22, "Region fixed effects", fe = "reg"),
  both(d22, "Province x size-class fixed effects", fe = "pxs"),
  # on the regular calendar: voted in June 2017 and again in June 2022, against
  # municipalities that did neither
  both(d22[(conc == 1 & v2017 == 1) | (conc == 0 & v2017 == 0)], "Regular five-year calendar only"),
  # the calendar alone as instrument: "voted in June 2017" was fixed five years earlier
  both(d22, "Instrument: voted for mayor in June 2017", z = "v2017"),
  both(d22[stable_size == 1], "Stable electorate (no mergers)"),
  both(d22[e22 < 15000], "Fewer than 15,000 electors"),
  both(d22s, "Adding Sardinia"),
  with_seed(20261125, both(complete(d22, covs22), "Pre-treatment covariates", x = covs22)),
  # Question 1 asked to repeal the Severino law, which also suspends local
  # administrators, mayors included, after a conviction: the one question
  # about mayors. Leaving it out checks that it does not drive the result.
  with_seed(20261126, both(make_fd(B, attr, "2022", 2:5), "Questions 2 to 5 only (without the Severino law)")))
fwrite(rob22, file.path(tabs, "robustness_2022.csv")); show(rob22)

# ---- September 2020 (baseline December 2016 unless stated) ----
# In six ordinary-statute regions the regional council was elected the same day,
# which raised turnout everywhere in those regions: we also split by that.
d20 <- make_fd(B, attr, "2020", 1, base = "2016D")
d20[, pxs := paste(prov, sizebin)]
add_covs(d20)
cat("\nRobustness, September 2020\n")
rob20 <- rbind(
  from04("2020"),
  both(d20, "Standard errors clustered by province", cl = "prov"),
  both(make_fd(B, attr, "2020", 1, base = c("2016D", "2026")), "Baseline: December 2016 and March 2026"),
  both(make_fd(B, attr, "2020", 1, base = "2016A"), "Baseline: April 2016"),
  both(d20, "No fixed effects", fe = NULL),
  both(d20, "Region fixed effects", fe = "reg"),
  both(d20, "Province x size-class fixed effects", fe = "pxs"),
  both(d20[(conc == 1 & v2015 == 1) | (conc == 0 & v2015 == 0)], "Regular five-year calendar only"),
  both(d20[stable_size == 1], "Stable electorate (no mergers)"),
  both(d20[e22 < 15000], "Fewer than 15,000 electors"),
  both(d20[regional20 == 0], "Regions without a regional election that day"),
  both(d20[regional20 == 1], "Regions with a regional election that day"),
  with_seed(20261127, both(complete(d20, covs20), "Pre-treatment covariates", x = covs20)))
fwrite(rob20, file.path(tabs, "robustness_2020.csv")); show(rob20)

# Figure: the gap under every specification
rf <- rbind(cbind(ref = "June 2022 (quorum)", rob22), cbind(ref = "September 2020 (no quorum)", rob20))
rf[, spec := factor(spec, levels = rev(unique(spec)))]
rf[, series := factor(weighting, levels = c("unweighted", "weighted"),
                      labels = c("Every municipality counts the same", "Every elector counts the same"))]
dodge <- position_dodge(width = 0.6)
pr <- ggplot(rf, aes(100 * gap, spec, colour = series, shape = series, group = series)) +
  geom_vline(xintercept = 0, colour = rule_zero, linewidth = 0.3) +
  geom_linerange(aes(xmin = 100 * gap_lo, xmax = 100 * gap_hi), position = dodge, linewidth = 0.45) +
  geom_point(position = dodge, size = 1.8) +
  scale_colour_manual(values = c(col_blue, col_orange)) + scale_shape_manual(values = c(16, 17)) +
  facet_wrap(~ref, scales = "free") +
  labs(x = "Gap: compliers minus regular voters, YES share (percentage points)", y = NULL) +
  theme(panel.grid.major.x = element_line(colour = rule_grid, linewidth = 0.3),
        panel.grid.major.y = element_blank())
save_fig(pr, "figS_robustness", width = 9.5, height = 4.6)

# =====================================================================
# 2. Sensitivity to pre-existing differences (June 2022)
# =====================================================================
# Step 1. For each referendum in which the 2022 group had NO mayoral election,
#   estimate the same comparison as in June 2022 (change since April 2016,
#   2022 group against the others in the province). Any difference found there
#   cannot be due to a mayoral election: it measures how unlike the two groups
#   are for other reasons. Municipalities that had their own local election in
#   that referendum are left out.
# Step 2. Subtract each of these "placebo" differences from the June 2022 ones
#   and recompute the gap, as if the same spurious difference were hiding in
#   June 2022.
# Step 3. Worst case: take the largest placebo difference in YES votes and in
#   NO votes per elector and apply them in the direction that shrinks the gap
#   most, and in the direction that widens it most.
# The algebra: with shifts sY and sN subtracted from the YES and NO effects,
#   thetaC = (rhoY - sY) / (rhoY - sY + rhoN - sN)
#   thetaA = (Y1 - rhoY + sY) / (V1 - rhoY + sY - rhoN + sN)
# What this guarantees is CONDITIONAL: if the hidden 2022 difference is no
# larger than the largest seen in the five placebo referendums, the gap stays
# within the worst-case rows. A larger hidden difference is not ruled out.
adj_gap <- function(d, w, shiftY = 0, shiftN = 0) {
  aw <- att_w(d$conc, d$prov, if (is.null(w)) NULL else d[[w]])   # as in derived()
  k <- aw > 0; d <- d[k]; aw <- aw[k]
  rY <- fast_rho(d$dY, d$conc, d$prov, aw) - shiftY
  rN <- fast_rho(d$dN, d$conc, d$prov, aw) - shiftN
  tr <- d$conc == 1; wt <- aw[tr]
  Y1 <- sum(wt * d$yes_pe[tr]) / sum(wt); V1 <- sum(wt * d$valid_pe[tr]) / sum(wt)
  thC <- rY / (rY + rN); thA <- (Y1 - rY) / (V1 - rY - rN)
  c(thetaC = thC, thetaA = thA, gap = thC - thA)
}
placebo_refs <- c("2011" = "June 2011", "2016D" = "December 2016", "2020" = "September 2020",
                  "2025" = "June 2025", "2026" = "March 2026")
sens <- rbindlist(lapply(c("unweighted", "weighted"), function(wt) {
  w <- if (wt == "weighted") "electors" else NULL
  pl <- rbindlist(lapply(names(placebo_refs), function(r) {
    d <- make_fd(B, attr, r, base = "2016A")[conc == 0 & !is.na(dT)]
    e <- derived(d, z = "conc22", w = w)
    data.table(case = paste("Placebo:", placebo_refs[r]), placebo_turnout = e["pi"],
               placebo_yes = e["rhoY"], placebo_no = e["rhoN"])
  }))
  pl <- cbind(pl, t(mapply(function(y, n) adj_gap(d22, w, y, n), pl$placebo_yes, pl$placebo_no)))
  mY <- max(abs(pl$placebo_yes)); mN <- max(abs(pl$placebo_no))
  grid <- CJ(sy = c(-1, 1), sn = c(-1, 1))
  wc <- t(mapply(function(sy, sn) adj_gap(d22, w, sy * mY, sn * mN), grid$sy, grid$sn))
  rbind(data.table(weighting = wt, case = "As estimated", placebo_turnout = NA, placebo_yes = NA, placebo_no = NA,
                   t(adj_gap(d22, w))),
        data.table(weighting = wt, pl),
        data.table(weighting = wt, case = c("Worst case: smallest gap", "Worst case: largest gap"),
                   placebo_turnout = NA, placebo_yes = c(mY, mY), placebo_no = c(mN, mN),
                   wc[c(which.max(wc[, "gap"]), which.min(wc[, "gap"])), , drop = FALSE]))
}))
fwrite(sens, file.path(tabs, "sensitivity_pretests.csv"))

# How uncertain is the gap once the March 2026 differences are subtracted?
# Those differences are themselves estimated, so both they and the June 2022
# effects are recomputed on the same resampled municipalities, and the
# adjusted gap is recomputed each time (499 draws). The interval says how
# precisely we know the adjusted gap; it does not make March 2026 a pretest
# (it comes after 2022).
d26 <- make_fd(B, attr, "2026", base = "2016A")[conc == 0 & !is.na(dT)]
i22 <- split(seq_len(nrow(d22)), d22$key); i26 <- split(seq_len(nrow(d26)), d26$key)
keys <- names(i22)
sens26 <- rbindlist(lapply(c("unweighted", "weighted"), function(wt) {
  w <- if (wt == "weighted") "electors" else NULL
  one <- function(k) {
    e <- derived(d26[unlist(i26[k[k %in% names(i26)]], use.names = FALSE)], z = "conc22", w = w)
    adj_gap(d22[unlist(i22[k], use.names = FALSE)], w, unname(e["rhoY"]), unname(e["rhoN"]))[["gap"]]
  }
  pt_est <- one(keys)
  bt <- with_seed(20261128, replicate(R_ROB, one(sample(keys, length(keys), replace = TRUE))))
  data.table(weighting = wt, case = "Placebo: March 2026", gap = pt_est, gap_se = sd(bt),
             gap_lo = quantile(bt, 0.025), gap_hi = quantile(bt, 0.975), draws = R_ROB)
}))
fwrite(sens26, file.path(tabs, "sensitivity_march2026_interval.csv"))
cat("\nGap adjusted for the March 2026 differences, with a joint bootstrap interval\n")
print(sens26[, .(weighting, gap = pp(gap), se = pp(gap_se), interval = sprintf("[%s, %s]", pp(gap_lo), pp(gap_hi)))])
cat("\nSensitivity of the 2022 gap to pre-existing differences (percentage points)\n")
print(sens[, .(weighting, case, `placebo turnout` = pp(placebo_turnout, 2), `placebo YES` = pp(placebo_yes, 2),
               `placebo NO` = pp(placebo_no, 2), `complier YES` = pp(thetaC), `regular YES` = pp(thetaA), gap = pp(gap))])

# =====================================================================
# 3. Differences across groups (June 2022)
# =====================================================================
# The same estimate within groups of municipalities. Terciles split the
# municipalities into three equal groups, from lowest to highest.
terc <- function(x, name) cut(x, quantile(x, c(0, 1/3, 2/3, 1), na.rm = TRUE), include.lowest = TRUE,
                              labels = paste(name, c("low third", "middle third", "high third"), sep = ": "))
d22[, right_t := terc(sh18_right, "Centre-right vote 2018")]
d22[, edu_t   := terc(sh_tertiary, "Tertiary education")]
# type of mayoral race, known only where there was one: each type is compared with
# all municipalities without a mayoral election, within province and size class
d22[, race := fifelse(conc == 0, "control", fifelse(n_cand == 1, "Mayoral race: one candidate only",
                      fifelse(margin < 0.2, "Mayoral race: margin below 20 points", "Mayoral race: margin 20 points or more")))]
# Different elections bring out different voters (a point raised by the TA,
# 24 Nov 2026). Our compliers are those a MAYORAL election brings out. To see
# whether they depend on how far the mayoral electorate differs from that of a
# national vote, we compare, in each concurrent municipality, turnout in its
# 12 June 2022 mayoral election with its turnout in the May 2019 European
# election ("mayoral pull"). Where the pull is high, the mayoral election
# brings out many people who skipped the European vote; where it is low or
# negative, it brings out about the same electorate as a national vote.
# Municipalities that also elected their mayor in May 2019 are left out of
# these groups: that mayoral election raised their European turnout too.
mt22 <- B[ref_id == "2022" & q == 1 & concurrent == 1, .(key, mayoral_turnout = local_voters / local_electors)]
d22 <- merge(d22, mt22, by = "key", all.x = TRUE)
d22[, pull := fifelse(conc == 1 & v2019 == 0, mayoral_turnout - turnout19, NA_real_)]
pull_cut <- quantile(d22$pull, c(0, 1/3, 2/3, 1), na.rm = TRUE)
d22[, pull_t := fifelse(conc == 0, "control",
                        as.character(cut(pull, pull_cut, include.lowest = TRUE,
                                         labels = paste("Mayoral minus European turnout:", c("low third", "middle third", "high third")))))]
cat("\nDifferences across groups, June 2022\n")
het <- rbind(
  rbindlist(lapply(levels(d22$sizebin), function(s) both(d22[sizebin == s], paste("Electors:", s), R = R_HET))),
  rbindlist(lapply(c("North", "Centre", "South"), function(m) both(d22[macro == m], paste("Area:", m), R = R_HET))),
  rbindlist(lapply(levels(d22$right_t), function(g) both(d22[right_t == g], g, R = R_HET))),
  rbindlist(lapply(levels(d22$edu_t), function(g) both(d22[edu_t == g], g, R = R_HET))),
  rbindlist(lapply(setdiff(unique(d22$race), "control"), function(g)
    both(d22[race %in% c("control", g)], g, R = R_HET, fe = "pxs"))),
  rbindlist(lapply(paste("Mayoral minus European turnout:", c("low third", "middle third", "high third")),
                   function(g) with_seed(20261129, both(d22[pull_t %in% c("control", g)], g, R = R_HET)))))
fwrite(het, file.path(tabs, "heterogeneity_2022.csv")); show(het)

# The two electorates side by side, by area: turnout in the mayoral election of
# 12 June 2022, in the European election of May 2019 and in the referendums of
# April 2016 and June 2022, in the same concurrent municipalities (elector-
# weighted; municipalities with a mayoral election in May 2019 left out, as above).
el <- d22[conc == 1 & v2019 == 0 & !is.na(pull)]
el_sum <- function(x, area) x[, .(area = area, municipalities = .N, cut_low = pull_cut[2], cut_high = pull_cut[3],
                                  mayoral_2022 = weighted.mean(mayoral_turnout, electors),
                                  european_2019 = weighted.mean(turnout19, electors),
                                  referendum_2016A = weighted.mean(turnout_b, electors),
                                  referendum_2022 = weighted.mean(turnout, electors))]
elect <- rbind(el_sum(el, "All"), rbindlist(lapply(c("North", "Centre", "South"), function(m) el_sum(el[macro == m], m))))
fwrite(elect, file.path(tabs, "mayoral_vs_european_turnout.csv"))
cat("\nMayoral against European turnout in the concurrent municipalities (%)\n")
print(elect[, .(area, municipalities, mayoral = pp(mayoral_2022), european = pp(european_2019),
                `ref. 2016` = pp(referendum_2016A), `ref. 2022` = pp(referendum_2022))])

hf <- copy(het)
hf[, spec := factor(spec, levels = rev(unique(spec)))]
hf[, series := factor(weighting, levels = c("unweighted", "weighted"),
                      labels = c("Every municipality counts the same", "Every elector counts the same"))]
ph <- ggplot(hf, aes(100 * gap, spec, colour = series, shape = series, group = series)) +
  geom_vline(xintercept = 0, colour = rule_zero, linewidth = 0.3) +
  geom_linerange(aes(xmin = 100 * gap_lo, xmax = 100 * gap_hi), position = dodge, linewidth = 0.45) +
  geom_point(position = dodge, size = 1.8) +
  scale_colour_manual(values = c(col_blue, col_orange)) + scale_shape_manual(values = c(16, 17)) +
  labs(x = "Gap: compliers minus regular voters, YES share (percentage points), June 2022", y = NULL) +
  theme(panel.grid.major.x = element_line(colour = rule_grid, linewidth = 0.3),
        panel.grid.major.y = element_blank())
save_fig(ph, "figS_heterogeneity", width = 7, height = 4.8)

# =====================================================================
# 4. Who declines the ballot (June 2022)
# =====================================================================
# Across the municipalities that voted for mayor on 12 June 2022, is ballot
# refusal higher in some kinds of municipality? A regression of the share of
# local voters who declined on municipal characteristics, comparing within
# province. Each characteristic is standardised (divided by its standard
# deviation), so a coefficient reads: "one standard deviation more of this goes
# with so many more points of refusal". This describes; it does not explain why.
# One municipality is left out: in Castelguidone a single person voted in the
# mayoral election (one outside list, boycotted), so its share is meaningless.
# The rule: keep municipalities where at least 5% of local electors voted.
ro <- pan[ordinary == 1 & ref_id == "2022" & concurrent == 1 & !is.na(local_voters),
          .(local = local_voters[1], local_electors = local_electors[1], voters = mean(voters)), by = key]
ro <- merge(ro, attr, by = "key")[local / local_electors >= 0.05]
ro[, rolloff := (local - voters) / local]
z <- function(x) (x - mean(x, na.rm = TRUE)) / sd(x, na.rm = TRUE)
# Electors abroad: Italians living abroad are on the municipal roll but vote in the
# referendum by post. If they come back to vote for mayor they cannot take the
# referendum ballot, and would be counted as "declined" by mistake. Their share of
# the local electorate is therefore included, and checked separately below.
ro[, abroad := pmax(0, (local_electors - e22) / local_electors)]
ro[, `:=`(z_size = z(log(e22)), z_right = z(sh18_right), z_m5s = z(sh18_m5s), z_pd = z(sh18_pd),
          z_edu = z(sh_tertiary), z_inc = z(log(income2021)), z_old = z(sh65_2022),
          z_t19 = z(turnout19), z_abroad = z(abroad), one_cand = as.integer(n_cand == 1))]
f <- rolloff ~ z_size + z_right + z_m5s + z_pd + z_edu + z_inc + z_old + z_t19 + z_abroad + one_cand | prov
lab <- c(z_abroad = "Electors living abroad (share of local roll)", z_size = "Log electors", z_right = "Centre-right vote 2018", z_m5s = "Five Star vote 2018",
         z_pd = "Democratic Party vote 2018", z_edu = "Tertiary education", z_inc = "Log income per taxpayer",
         z_old = "Share aged 65 and over", z_t19 = "Turnout, European elections 2019",
         one_cand = "Mayoral race with one candidate (yes = 1)")
who <- rbindlist(lapply(c("unweighted", "weighted"), function(wt) {
  m <- if (wt == "weighted") feols(f, ro, weights = ~local, vcov = "hetero") else feols(f, ro, vcov = "hetero")
  ct <- as.data.table(coeftable(m), keep.rownames = "term")
  data.table(weighting = wt, characteristic = lab[ct$term], coef = ct$Estimate, se = ct$`Std. Error`,
             p = ct$`Pr(>|t|)`, n = nobs(m), within_r2 = r2(m, "wr2"))
}))
fwrite(who, file.path(tabs, "who_declines_2022.csv"))
cat("\nWho declines, June 2022: points of ballot refusal per standard deviation (", nrow(ro), "municipalities; mean refusal",
    pp(mean(ro$rolloff)), "%)\n")
print(dcast(who, characteristic ~ weighting, value.var = c("coef", "se"), fun.aggregate = function(v) round(100 * v, 2)))

# Is ballot refusal an artefact of electors abroad coming back to vote for mayor?
# Split the municipalities into four equal groups by the share of electors abroad
# and compute refusal in each, for June 2022 and September 2020. If returning
# emigrants drove the numbers, refusal would be near zero where few electors live
# abroad, and well above zero in 2020 where many do.
ab <- pan[ordinary == 1 & ref_id %in% c("2022", "2020") & concurrent == 1 & !is.na(local_voters),
          .(local = local_voters[1], local_electors = local_electors[1], voters = mean(voters),
            electors = mean(electors)), by = .(ref_id, key)][local / local_electors >= 0.05]
ab[, abroad := pmax(0, (local_electors - electors) / local_electors)]
ab[, quarter := cut(abroad, quantile(abroad, 0:4 / 4), include.lowest = TRUE,
                    labels = c("1 (fewest abroad)", "2", "3", "4 (most abroad)")), by = ref_id]
abt <- ab[, .(municipalities = .N, abroad_share = sum(local_electors - electors) / sum(local_electors),
              local_voters = sum(local), declined_share = (sum(local) - sum(voters)) / sum(local)),
          by = .(referendum = ref_id, quarter)][order(referendum, quarter)]
fwrite(abt, file.path(tabs, "ballot_refusal_by_electors_abroad.csv"))
cat("\nBallot refusal by share of electors living abroad\n")
print(abt[, .(referendum, quarter, municipalities, `abroad %` = pp(abroad_share), local_voters, `declined %` = pp(declined_share))])

# =====================================================================
# 5. Other quorum referendums: June 2025 and June 2009
# =====================================================================
# In both, the local elections on referendum day were RUNOFFS. A runoff
# happens only where no candidate won an absolute majority in the first round
# (for mayors, only in towns above 15,000 inhabitants; for provincial
# presidents in 2009, whatever the size), so these municipalities are a
# selected group and the comparison is weaker than in 2022. We report them as
# supporting evidence.
#   2025: 13 mayoral runoffs; baseline April 2016.
#   2009: baseline June 2011, the nearest referendum without local elections.
#     a. mayoral runoffs, in provinces that had no provincial runoff, compared
#        within province;
#     b. provincial runoffs, which involve whole provinces: municipalities are
#        compared within region, and provinces (not municipalities) are
#        resampled for the standard errors.
cat("\nOther quorum referendums\n")
d25 <- make_fd(B, attr, "2025", 1:5)
k09 <- B[ref_id == "2009", .(mun09 = as.integer(any(!is.na(local_voters_mun))),
                             prov09 = as.integer(any(!is.na(local_voters_prov)))), by = key]
d09 <- merge(make_fd(B, attr, "2009", base = "2011")[!is.na(dT)], k09, by = "key")
prov_runoff <- unique(d09[prov09 == 1]$prov)
other <- rbind(
  both(d25, "June 2025: mayoral runoffs, five questions"),
  both(make_fd(B, attr, "2025", 1:4), "June 2025: four labour questions"),
  both(make_fd(B, attr, "2025", 5), "June 2025: citizenship question"),
  both(d09[!prov %in% prov_runoff], "June 2009: mayoral runoffs (provinces without provincial runoff)", z = "mun09"),
  both(d09[mun09 == 0], "June 2009: provincial runoffs (within region)", z = "prov09", fe = "reg", cl = "prov"))
fwrite(other, file.path(tabs, "other_quorum_referendums.csv")); show(other)
cat("\nDone: tables in output/tables/, figures in output/figures/\n")
