# =====================================================================
#  helpers/estimation.R -- the estimation tools shared by scripts 03 to 06
#
#  Load with:  source("helpers/estimation.R")   (from scripts/)
#
#  WHAT IS IN HERE, IN PLAIN WORDS
#  The whole analysis rests on one comparison. Take a referendum held on the
#  same day as a mayoral election in some municipalities (the "concurrent"
#  ones). For every municipality, compute how much turnout and the YES, NO and
#  blank votes changed with respect to an earlier referendum in which nobody
#  had a local election. Then compare that change between concurrent and other
#  municipalities of the same province.
#
#    - The difference in turnout is the share of electors who voted in the
#      referendum only because the mayoral election brought them to the polling
#      station. We call them COMPLIERS.
#    - The differences in YES and NO votes say how those compliers voted.
#    - What is left of the votes in concurrent municipalities, once compliers
#      are taken out, belongs to the REGULAR VOTERS, who vote anyway.
#
#  WHOSE EFFECT: every quantity describes the electors (or, unweighted, the
#  municipalities) of the CONCURRENT municipalities, the "effect on the
#  treated". Each concurrent municipality is compared with the other
#  municipalities of its own province, and these comparisons are averaged
#  over the concurrent municipalities (see att_w()). The votes of regular
#  voters are then read in the same municipalities, so compliers and regular
#  voters always belong to the same population. (Until 23 Nov 2026 the
#  comparisons were plain province-fixed-effect regressions, which weight
#  provinces by how evenly they mix the two groups: a slightly different
#  population from the one whose votes were subtracted.)
#
#  The functions below do exactly this, step by step:
#    load_main_sample()  reads the panel and keeps the main sample
#    make_fd()           builds the "changes with respect to an earlier referendum"
#    att_w()             weights that make every comparison describe concurrent municipalities
#    fast_rho()          compares concurrent and other municipalities within province
#    derived()           turns those comparisons into complier and regular-voter shares
#    boot_derived()      repeats derived() on resampled data, to measure uncertainty
#    est()               puts everything in one row of results, with standard errors
#
#  SYMBOLS (the same as in the paper)
#    pi      effect on turnout = share of compliers among electors
#    rhoY    effect on YES votes per elector      rhoN  same for NO
#    rhoB    effect on blank and invalid ballots per elector
#    thetaC  YES share among compliers' valid votes  = rhoY / (rhoY + rhoN)
#    thetaA  YES share among regular voters' valid votes
#    gap     thetaC - thetaA  (negative: compliers are less favourable to YES)
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)   # fast tables
  library(fixest)       # regressions with fixed effects and robust standard errors
})
setFixest_notes(FALSE)

# ---------------------------------------------------------------------
# load_main_sample(): read the panel and prepare the two tables every script uses
#   B     the main sample: ordinary-statute municipalities present in all six
#         referendums 2016-2026, one row per municipality x referendum x question
#   attr  one row per municipality with its fixed characteristics
#   extra optional: special-statute regions to add (e.g. "SARDEGNA"), used
#         only in robustness checks
# ---------------------------------------------------------------------
load_main_sample <- function(root = normalizePath(".."), extra = character(0)) {
  pan <- fread(file.path(root, "data", "processed", "panel.csv.gz"),
               colClasses = list(character = "istat"))
  B <- pan[(ordinary == 1 | rk22 %in% extra) & balanced == 1]
  B[, reg := rk22]
  # characteristics that do not change over time, read from the June 2022 rows
  keep <- c("key", "istat", "prov", "reg", "macro", "e16",
            grep("^v20", names(B), value = TRUE),
            "conc09", "conc20", "conc22", "conc25", "stable_size", "regional20",
            grep("^sh18_|^sh19_", names(B), value = TRUE), "turnout19",
            "pop2022", "pop2020", "sh65_2022", "sh1834_2022", "sh65_2020", "sh1834_2020",
            "income2021", "income2019",
            "sh_tertiary", "sh_primary_or_less", "area_km2", "altitude", "density")
  attr <- B[ref_id == "2022" & q == 1, c(keep, "electors", "n_cand", "margin"), with = FALSE]
  setnames(attr, "electors", "e22")
  # size classes by number of electors in 2022
  attr[, sizebin := cut(e22, c(0, 1000, 3000, 10000, 30000, Inf),
                        labels = c("<1k", "1-3k", "3-10k", "10-30k", ">30k"), right = FALSE)]
  list(pan = pan, B = B, attr = attr)
}

# ---------------------------------------------------------------------
# get_out(): one row per municipality for referendum r (questions qq).
# A referendum with several questions is averaged over them, so that each
# municipality counts once.
# ---------------------------------------------------------------------
get_out <- function(B, r, qq = NULL) {
  x <- B[ref_id == r]
  if (!is.null(qq)) x <- x[q %in% qq]
  x[, .(turnout = mean(turnout), yes_pe = mean(yes_pe), no_pe = mean(no_pe),
        valid_pe = mean(valid_pe), bi_pe = mean(blankinv_pe), electors = mean(electors),
        yes = sum(yes), no = sum(no), voters = mean(voters), conc = max(concurrent)), by = key]
}

# ---------------------------------------------------------------------
# make_fd(): the "first difference". For each municipality, the outcome in the
# target referendum minus the outcome in the baseline referendum (one in which
# no municipality had a local election). Differencing removes everything that
# is fixed about a municipality: its size, its politics, its habits.
#   target  referendum of interest ("2022", "2020", ...)
#   tq      questions of the target referendum (NULL = all)
#   base    baseline referendum(s); with several, their average is used
# Output columns: dT, dY, dN, dV, dB = change in turnout, YES, NO, valid votes
# and blank/invalid ballots, all per elector; conc = 1 if concurrent.
# ---------------------------------------------------------------------
make_fd <- function(B, attr, target, tq = NULL, base = "2016A") {
  tg <- get_out(B, target, tq)
  bs <- rbindlist(lapply(base, function(b) get_out(B, b)))
  bs <- bs[, lapply(.SD, mean), by = key, .SDcols = c("turnout", "yes_pe", "no_pe", "valid_pe", "bi_pe")]
  d <- merge(tg, bs, by = "key", suffixes = c("", "_b"))
  d[, `:=`(dT = turnout - turnout_b, dY = yes_pe - yes_pe_b, dN = no_pe - no_pe_b,
           dV = valid_pe - valid_pe_b, dB = bi_pe - bi_pe_b)]
  merge(d, attr, by = "key")
}

# ---------------------------------------------------------------------
# att_w(): the weights that make a within-province comparison describe the
# concurrent municipalities. In each province the other municipalities are
# reweighted so that together they weigh as much as that province's
# concurrent ones (in electors, or in municipalities when unweighted). A
# regression with province fixed effects and these weights then averages the
# province comparisons in proportion to each province's concurrent
# electorate: the effect on the electors of concurrent municipalities.
# Provinces without a concurrent municipality, or without a comparison
# municipality, get weight 0: they cannot supply a comparison (in the main
# samples every province with a concurrent municipality also has others).
#   z  1 = concurrent; g  province (or other group; NULL = whole country)
#   w  base weights (NULL = every municipality counts the same)
# ---------------------------------------------------------------------
att_w <- function(z, g = NULL, w = NULL) {
  w <- if (is.null(w)) rep(1, length(z)) else as.numeric(w)   # numeric: integer counts would overflow
  if (is.null(g)) g <- rep(1L, length(z))
  W1 <- ave(w * (z == 1), g, FUN = sum)       # concurrent weight in the province
  W0 <- ave(w * (z == 0), g, FUN = sum)       # comparison weight in the province
  out <- ifelse(z == 1, w, w * W1 / pmax(W0, 1e-300))
  out[W1 == 0 | W0 == 0] <- 0
  out
}

# ---------------------------------------------------------------------
# fast_rho(): average difference in y between municipalities with z = 1 and
# z = 0, comparing only within the same group g (the province). This is the
# coefficient of a regression of y on z with province fixed effects; it is
# written by hand because the bootstrap calls it many thousands of times.
#   w  weights (from att_w(), so that the result is the effect on the treated)
# ---------------------------------------------------------------------
fast_rho <- function(y, z, g, w = NULL) {
  if (is.null(w)) w <- rep(1, length(y))
  if (is.null(g)) g <- rep(1L, length(y))
  dt <- data.table(y = y, z = z, g = g, w = w)
  dt[, `:=`(yt = y - sum(w * y) / sum(w), zt = z - sum(w * z) / sum(w)), by = g]
  dt[, sum(w * zt * yt) / sum(w * zt^2)]
}

# ---------------------------------------------------------------------
# fast_rho_x(): the same comparison, holding fixed some characteristics of
# the municipalities (covariates such as size, income or past party votes).
# It is the coefficient of z in a regression of y on z, the covariates and
# province fixed effects. Computed in two steps (Frisch-Waugh-Lovell):
#   1. take out the province averages from y, z and the covariates;
#   2. take out of z the part the covariates predict; the comparison is then
#      between municipalities that are concurrent "beyond what their
#      characteristics would suggest".
#   Y  matrix of outcomes (one column each); X  matrix of covariates
# Returns one coefficient per column of Y.
# ---------------------------------------------------------------------
fast_rho_x <- function(Y, z, g, w, X) {
  if (is.null(g)) g <- rep(1L, length(z))
  dm <- function(M) {                               # subtract the weighted province mean
    M <- as.matrix(M)
    sw <- rowsum(w, g)[as.character(g), 1]
    M - rowsum(M * w, g)[as.character(g), , drop = FALSE] / sw
  }
  Yd <- dm(Y); zd <- dm(z)[, 1]; Xd <- dm(X)
  b  <- solve(crossprod(Xd * w, Xd), crossprod(Xd * w, zd))   # what the covariates predict of z
  zt <- zd - drop(Xd %*% b)
  colSums(w * zt * Yd) / sum(w * zt^2)
}

# ---------------------------------------------------------------------
# derived(): from the four comparisons to the quantities of interest.
#   compliers' YES share      thetaC = rhoY / (rhoY + rhoN)
#   regular voters' YES share thetaA = (YES - rhoY) / (valid - rhoY - rhoN),
#       computed in concurrent municipalities: their observed votes minus the
#       votes attributed to compliers
#   bi_share    share of compliers who cast a blank or invalid ballot
#   valid_rate  share of compliers who cast a valid vote
# All comparisons and the observed votes use the same weights (att_w()), so
# every quantity refers to the same concurrent municipalities.
# ---------------------------------------------------------------------
#   x   optional covariates (names of columns of d) held fixed in the comparisons
derived <- function(d, z = "conc", fe = "prov", w = NULL, x = NULL) {
  g  <- if (is.null(fe)) NULL else d[[fe]]
  aw <- att_w(d[[z]], g, if (is.null(w)) NULL else d[[w]])
  keep <- aw > 0
  d <- d[keep]; aw <- aw[keep]; if (!is.null(g)) g <- g[keep]
  if (is.null(x)) {
    rT <- fast_rho(d$dT, d[[z]], g, aw); rY <- fast_rho(d$dY, d[[z]], g, aw)
    rN <- fast_rho(d$dN, d[[z]], g, aw); rB <- fast_rho(d$dB, d[[z]], g, aw)
  } else {
    r <- fast_rho_x(as.matrix(d[, .(dT, dY, dN, dB)]), d[[z]], g, aw, as.matrix(d[, x, with = FALSE]))
    rT <- r[["dT"]]; rY <- r[["dY"]]; rN <- r[["dN"]]; rB <- r[["dB"]]
  }
  rV <- rY + rN
  tr <- d[[z]] == 1
  wt <- aw[tr]                                   # for concurrent municipalities: their own weight
  Y1 <- sum(wt * d$yes_pe[tr]) / sum(wt); V1 <- sum(wt * d$valid_pe[tr]) / sum(wt)
  thC <- rY / rV; thA <- (Y1 - rY) / (V1 - rV)
  c(pi = rT, rhoY = rY, rhoN = rN, rhoB = rB, thetaC = thC, thetaA = thA, gap = thC - thA,
    yes_of_compliers = rY / rT, bi_share = rB / rT, valid_rate = rV / rT)
}

# ---------------------------------------------------------------------
# boot_derived(): the bootstrap. thetaA and the gap are ratios of several
# estimates, so their uncertainty has no simple formula. We draw municipalities
# at random with replacement, R times, recompute derived() each time, and read
# the uncertainty from how much the results vary.
#   cl  what is resampled: "key" = municipalities; "prov" = whole provinces
# ---------------------------------------------------------------------
boot_derived <- function(d, z = "conc", fe = "prov", w = NULL, cl = "key", R = 999, x = NULL) {
  ids <- unique(d[[cl]])
  idx <- split(seq_len(nrow(d)), d[[cl]])
  t(sapply(seq_len(R), function(b) {
    s <- sample(ids, length(ids), replace = TRUE)
    rows <- unlist(idx[as.character(s)], use.names = FALSE)
    db <- d[rows]
    if (cl != "key" && !is.null(fe) && fe == "prov") {
      # a province drawn twice enters as two separate provinces
      db[, prov := paste(prov, rep(seq_along(s), lengths(idx[as.character(s)])))]
    }
    derived(db, z, fe, w, x)
  }))
}

# ---------------------------------------------------------------------
# est(): the full set of results for one comparison, in one row.
# Regressions (fixest) give the effects; every reported standard error and
# 95% interval comes from the same bootstrap draws. The regressions' robust
# standard errors treat the att_w() weights as fixed, but those weights are
# themselves estimated from the sample (the ratio of treated to comparison
# electors in each province), so with elector weights the regression standard
# errors are too small (for thetaC, about two thirds of the bootstrap ones).
# They are kept as *_se_reg for reference; the first-stage F uses them.
# Because all bootstrap standard errors come from the same draws,
# var(gap) = var(thetaC) + var(thetaA) - 2 cov_CA holds exactly.
#   z   the instrument: 1 if the municipality had a local election that day
#   fe  fixed effects ("prov" = compare within province; NULL = none)
#   w   weights (NULL = every municipality counts the same; "electors" =
#       every elector counts the same)
#   cl  cluster for standard errors ("key" = municipality)
#   x   optional covariates held fixed (names of columns of d; rows with a
#       missing covariate must be removed beforehand)
# The regressions use the att_w() weights, so their coefficients equal the
# comparisons inside derived(); municipalities with weight 0 (provinces
# without a comparison) are left out, and n counts the municipalities used.
# The 95% intervals are percentiles of the bootstrap draws; boot_failed counts
# draws in which the gap could not be computed (left out of the summaries).
# ---------------------------------------------------------------------
est <- function(d, z = "conc", fe = "prov", w = NULL, cl = "key", label = "", R = 999, x = NULL) {
  rhs_x  <- if (is.null(x)) "" else paste0(" + ", paste(x, collapse = " + "))
  rhs_fe <- paste0(rhs_x, if (is.null(fe)) "" else paste0(" | ", fe))
  n_sample <- nrow(d); n_treated_sample <- sum(d[[z]])
  d <- copy(d)
  d[, att_weight := att_w(d[[z]], if (is.null(fe)) NULL else d[[fe]], if (is.null(w)) NULL else d[[w]])]
  d <- d[att_weight > 0]
  wf <- ~att_weight
  cf <- as.formula(paste0("~", cl))
  # first stage (turnout) and reduced forms (YES, NO, blank/invalid)
  fs  <- feols(as.formula(paste0("dT ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  rfY <- feols(as.formula(paste0("dY ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  rfN <- feols(as.formula(paste0("dN ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  rfB <- feols(as.formula(paste0("dB ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  # two-stage least squares: YES votes per extra valid vote (= thetaC), per extra
  # voter, and blank/invalid ballots per extra voter
  ivfe <- paste0(rhs_x, if (is.null(fe)) " | " else paste0(" | ", fe, " | "))
  ivC <- feols(as.formula(paste0("dY ~ 1", ivfe, "dV ~ ", z)), d, weights = wf, cluster = cf)
  ivY <- feols(as.formula(paste0("dY ~ 1", ivfe, "dT ~ ", z)), d, weights = wf, cluster = cf)
  ivB <- feols(as.formula(paste0("dB ~ 1", ivfe, "dT ~ ", z)), d, weights = wf, cluster = cf)
  dv <- derived(d, z, fe, w, x)
  bt <- boot_derived(d, z, fe, w, cl, R, x)
  ok <- is.finite(bt[, "gap"])
  bt <- bt[ok, , drop = FALSE]
  se <- apply(bt, 2, sd)
  q  <- apply(bt, 2, quantile, probs = c(0.025, 0.975))
  data.table(label = label, n = nobs(fs), n_treated = sum(d[[z]]),
             n_sample = n_sample, n_treated_sample = n_treated_sample,
             boot_failed = sum(!ok),
             pi = coef(fs)[z], pi_se = se["pi"], pi_se_reg = se(fs)[z], F = (coef(fs)[z] / se(fs)[z])^2,
             rhoY = coef(rfY)[z], rhoY_se = se["rhoY"], rhoN = coef(rfN)[z], rhoN_se = se["rhoN"],
             rhoB = coef(rfB)[z], rhoB_se = se["rhoB"],
             thetaC = coef(ivC)["fit_dV"], thetaC_se = se["thetaC"], thetaC_se_reg = se(ivC)["fit_dV"],
             thetaC_lo = q[1, "thetaC"], thetaC_hi = q[2, "thetaC"],
             yes_of_compliers = coef(ivY)["fit_dT"], yes_of_compliers_se = se["yes_of_compliers"],
             bi_share = coef(ivB)["fit_dT"], bi_share_se = se["bi_share"],
             thetaA = dv["thetaA"], thetaA_se = se["thetaA"],
             thetaA_lo = q[1, "thetaA"], thetaA_hi = q[2, "thetaA"],
             cov_CA = cov(bt[, "thetaC"], bt[, "thetaA"]),
             gap = dv["gap"], gap_se = se["gap"], gap_lo = q[1, "gap"], gap_hi = q[2, "gap"],
             valid_rate = dv["valid_rate"])
}
