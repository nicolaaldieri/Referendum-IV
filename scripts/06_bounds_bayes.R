# =====================================================================
#  06_bounds_bayes.R -- would the June 2022 referendums have passed if more
#  people had come to the polling station?  (hypothesis H4)
#
#  Run from scripts/ after 02_build_panel.R:   Rscript 06_bounds_bayes.R   (about 25 minutes)
#  Quick test run with fewer simulations:       FAST=1 Rscript 06_bounds_bayes.R
#
#  THE QUESTION
#  On 12 June 2022 five abrogative referendums on the justice system failed:
#  turnout was 20.5%, far below the 50% quorum, although YES won among those
#  who voted (53% to 73% of valid votes). In the 744 municipalities of our
#  main sample that also elected a mayor that day, many more people came to
#  the polling station. Some took the referendum ballot (the compliers), some
#  refused it (the decliners); a refused ballot does not count toward the
#  quorum. Would the referendums have passed with those people? Three steps,
#  from the fewest assumptions to the most:
#
#   1. WHERE THE MAYORAL ELECTION HAPPENED. In those 744 municipalities we
#      observe the referendum votes and the mayoral voters; the decliners are
#      the net shortfall, mayoral voters minus referendum voters (a lower
#      bound on refusals if some people voted in the referendum only, and
#      inflated by the small differences between the two electorates: see
#      04_main.R, part 3). How the decliners would have voted is unknown, so
#      we BOUND it: count them all as NO, then all as YES. No model is
#      involved; the bounds are conditional on reading the shortfall as
#      refusals.
#   2. EVERYWHERE ("universal concurrency"). What if every Italian
#      municipality had elected its mayor that day? For each municipality that
#      did not, the Bayesian model of helpers/bayes.R predicts how many extra
#      voters, YES and NO votes and decliners a mayoral election would have
#      brought. Each simulated draw of the model gives a national turnout and
#      national YES shares (voters abroad are left as they were: they cannot
#      vote for mayor from abroad). The share of draws in which turnout passes
#      50%, or YES passes 50%, is the probability we report. We do this under
#      the actual rules (decliners do not count) and with the decliners voting,
#      all NO or all YES.
#   3. FULL TURNOUT. If every elector had voted, how unfavourable to YES would
#      those who stayed home have to be for YES to lose? (the "breakdown value")
#
#  CHECKS
#   - The sampler: four chains must agree (R-hat below 1.01), and the same
#     model fitted in Stan (stan/effects_model.stan) must give the same answers.
#   - The prior: results with a tighter and a looser prior on how much
#     provinces differ.
#   - The assumptions of step 2: (a) a simple version without the model
#     (average effects by area and size, bootstrap); (b) cities of more than
#     30,000 electors capped by their own mayoral turnout: a referendum held
#     with a mayoral election cannot draw more voters than that election,
#     minus those who refuse the ballot; (c) special-statute regions left as
#     they were; (d) the same model without province effects, to see what
#     the partial pooling across provinces adds; (e) the earlier version of
#     the model, with April 2016 turnout as the referendum-turnout predictor,
#     with and without province effects (why the main model uses 2011 and
#     December 2016 instead: see part 0); (f) own mayoral turnout adjusted
#     for its election day (see part 0: the last mayoral election of most
#     concurrent municipalities was held on its own, in June 2017, while
#     that of most other municipalities coincided with the European
#     elections of May 2019 or the referendum of September 2020, which may
#     have raised it).
#
#  WHERE THE LOCAL ELECTIONS ARE NOT IN THE MINISTRY'S FILES
#  The Ministry's files do not cover Sicily, Friuli-Venezia Giulia, Trentino-
#  Alto Adige and Valle d'Aosta, which run their own municipal elections. The
#  municipalities there that voted for mayor on 12 June 2022 come from the
#  official regional lists (scripts/00b_special_statute_2022.py: 120 in
#  Sicily, 33 in Friuli-Venezia Giulia, none in the other two). Until 23 Nov
#  2026 we inferred them from a jump in referendum turnout of more than 5
#  points since April 2016; that rule used the outcome itself, so it is now
#  only checked against the official lists (h4_special_statute.csv).
#
#  INPUT : data/processed/panel.csv.gz, data/processed/local_elections.csv.gz,
#          data/processed/special_statute_comunali_20220612.csv,
#          data/raw/referendum/referendum-20220612/12062022_ReferendumItaliaPiùEstero_Scrutini.xlsx
#          (national totals including voters abroad)
#  OUTPUT: output/tables/h4_bounds_concurrent.csv     step 1
#          output/tables/h4_universal_concurrency.csv  step 2: main model and checks
#          output/tables/h4_full_turnout.csv           step 3
#          output/tables/h4_special_statute.csv        official lists against the old turnout-jump rule
#          output/tables/bayes_last_mayoral_dates.csv  the election day behind each municipality's predictor
#          output/tables/bayes_coefficients.csv        what predicts the effects (main model, checks d to f)
#          output/tables/bayes_diagnostics.csv         convergence and in-sample checks
#          output/tables/bayes_gibbs_vs_stan.csv       the Stan check
#          output/tables/bayes_prior_sensitivity.csv   the prior check
#          output/figures/fig3_outcome.pdf/.png        Figure 3
# =====================================================================

source("helpers/estimation.R")
source("helpers/bayes.R")
source("helpers/plot_style.R")
suppressPackageStartupMessages(library(readxl))
set.seed(20261104)

FAST   <- identical(Sys.getenv("FAST"), "1")
ITERS  <- if (FAST) 450 else 1250     # Gibbs iterations per chain
BURN   <- if (FAST) 150 else 250      # warm-up iterations, discarded
THIN   <- 2                           # keep one draw in two: 4 chains x 500 = 2,000 draws
R_BOOT <- if (FAST) 49 else 499       # bootstrap samples for the simple version
S0     <- 0.05                        # prior scale of differences between provinces
PSI    <- 0.05                        # prior scale of municipality noise

root <- normalizePath("..")
tabs <- file.path(root, "output", "tables")
L <- load_main_sample(root); pan <- L$pan; B <- L$B; attr <- L$attr
q22 <- c("Q1 Severino law", "Q2 Pre-trial detention", "Q3 Separation of functions",
         "Q4 Judicial councils", "Q5 CSM candidacies")
pc <- function(x, d = 1) formatC(100 * x, format = "f", digits = d)
t_start <- Sys.time()

# =====================================================================
# 0. The data
# =====================================================================
# National totals, Italy plus abroad: the quorum counts every elector
f_nat <- list.files(file.path(root, "data", "raw", "referendum", "referendum-20220612"),
                    pattern = "Italia.*Estero_Scrutini", full.names = TRUE)
nat <- as.data.table(read_excel(f_nat))[, .(q = as.integer(NUMREFERENDUM), E = as.numeric(ELETTORITOTALI),
                                            V = as.numeric(NUMVOTANTITOTALI), Y = as.numeric(VOTIVALIDISI),
                                            N = as.numeric(VOTIVALIDINO))]
# Every municipality in Italy, June 2022, one row per question
all22 <- pan[ref_id == "2022", .(key, istat, q, prov, macro, rk22, ordinary, electors, voters, yes, no,
                                 conc = concurrent, declined)]
# Voters abroad = national totals minus the sum over municipalities
abroad <- merge(nat, all22[, .(Ei = sum(electors), Vi = sum(voters), Yi = sum(yes), Ni = sum(no)), by = q], by = "q")
abroad <- abroad[, .(q, E_tot = E, E_ab = E - Ei, V_ab = V - Vi, Y_ab = Y - Yi, N_ab = N - Ni)]
cat("Electors in Italy and abroad:", format(abroad$E_tot[1], big.mark = ","), "| abroad:",
    format(abroad$E_ab[1], big.mark = ","), "| turnout abroad:", pc(abroad[1, V_ab / E_ab]), "%\n")

# ---------------------------------------------------------------------
# Which municipalities elected a mayor on 12 June 2022? Known from the
# Ministry's files in ordinary-statute regions and Sardinia, and from the
# official regional lists in Sicily and Friuli-Venezia Giulia (none voted in
# Trentino-Alto Adige or Valle d'Aosta that day; see the header). The old
# turnout-jump rule is kept only to show how far it was from the official
# lists, municipality by municipality and in electors.
# ---------------------------------------------------------------------
sp22 <- fread(file.path(root, "data", "processed", "special_statute_comunali_20220612.csv"),
              colClasses = list(character = "pro_com_t"))
t16 <- pan[ref_id == "2016A", .(T16 = mean(turnout)), by = key]
cs <- all22[, .(T22 = sum(voters) / sum(electors), conc = max(conc), e22 = mean(electors)),
            by = .(key, istat, rk22, ordinary)]
cs <- merge(cs, t16, by = "key", all.x = TRUE)
cs[, `:=`(known = ordinary == 1 | rk22 == "SARDEGNA", jump = !is.na(T16) & T22 - T16 > 0.05)]
cs[, official := fifelse(known, conc == 1, istat %in% sp22$pro_com_t)]
stopifnot(cs[known == FALSE, sum(official)] == nrow(sp22))
rule_check <- function(x) x[, .(municipalities = .N, official = sum(official), flagged = sum(jump),
                                share_right = mean(jump == official),
                                false_positives = sum(jump & !official), false_negatives = sum(!jump & official),
                                electors_official = sum(e22[official]), electors_flagged = sum(e22[jump]),
                                electors_false_positives = sum(e22[jump & !official]),
                                electors_false_negatives = sum(e22[!jump & official]))]
rule <- rbind(cbind(group = "Ordinary-statute regions and Sardinia (rule not used)", rule_check(cs[known == TRUE & !is.na(T16)])),
              cs[known == FALSE, rule_check(.SD), by = .(group = rk22)])
fwrite(rule, file.path(tabs, "h4_special_statute.csv"))
cat("Official lists against the old turnout-jump rule:\n"); print(rule)
cs[, conc_all := official]

# ---------------------------------------------------------------------
# What we know about every municipality: area, size, province, turnout at
# its own last mayoral election (first round, from 1 January 2016 to the day
# before 12 June 2022, for every municipality: never the same-day election of
# the concurrent ones), and its habitual referendum turnout: the average of
# the June 2011 and December 2016 referendums. Not April 2016: April 2016 is
# the starting point of the effects themselves, so a municipality with an
# unusually high turnout that day shows a smaller change for that reason
# alone (regression to the mean), and the predictor would look stronger than
# it is. April 2016 turnout (T16) is kept for check (e). Missing values
# (special-statute regions, a few merged municipalities) are replaced by the
# average of the same area and size.
# ---------------------------------------------------------------------
le <- fread(file.path(root, "data", "processed", "local_elections.csv.gz"))
last <- le[type == "municipal" & turno == 1 & date >= as.IDate("2016-01-01") & date < as.IDate("2022-06-12")]
setorder(last, key, -date)
last <- last[, .SD[1], by = key][, .(key, L_last = m_turnout, L_date = date)]
tref <- pan[ref_id %in% c("2011", "2016D"), .(turn = mean(turnout)), by = .(key, ref_id)][, .(Tref = mean(turn)), by = key]
sizes <- c("<1k", "1-3k", "3-10k", "10-30k", ">30k")
mun <- merge(cs[, .(key, rk22, known, conc_all, e22, T16)], unique(all22[, .(key, prov, macro)]), by = "key")
mun <- merge(mun, last, by = "key", all.x = TRUE)
mun <- merge(mun, tref, by = "key", all.x = TRUE)
cat("Referendum turnout in 2011 or December 2016 known for", pc(mun[, sum(e22[!is.na(Tref)]) / sum(e22)]),
    "% of electors\n")
mun[, sizebin := cut(e22, c(0, 1000, 3000, 10000, 30000, Inf), labels = sizes, right = FALSE)]
mun[, cell := factor(paste(macro, sizebin, sep = ": "),
                     levels = as.vector(t(outer(c("North", "Centre", "South"), sizes, paste, sep = ": "))))]
mun[, L_missing := is.na(L_last)]
mun[, T16 := fifelse(is.na(T16), mean(T16, na.rm = TRUE), T16), by = cell]
mun[, Tref := fifelse(is.na(Tref), mean(Tref, na.rm = TRUE), Tref), by = cell]

# Check (f): the election day. Most concurrent municipalities last elected
# their mayor on 11 June 2017, a day with no other vote; most of the others
# did so on 26 May 2019 (with the European elections) or 20 September 2020
# (with the constitutional referendum), when the other vote may have raised
# mayoral turnout. A model that learns from 2017 turnouts and is applied to
# 2019 turnouts would then predict too many extra voters. The adjusted
# predictor removes the effect of the day: a regression of own mayoral
# turnout on the election day, the area-by-size cells and habitual
# referendum turnout (elector-weighted, all municipalities with a known
# turnout) estimates how much higher turnout was on each day than on 11 June
# 2017 for comparable municipalities; that difference is subtracted.
dfit <- mun[L_missing == FALSE]
dfit[, day := relevel(factor(as.character(L_date)), ref = "2017-06-11")]
day_fit <- lm(L_last ~ day + cell + Tref, data = dfit, weights = e22)
day_eff <- coef(day_fit)[grep("^day", names(coef(day_fit)))]
day_eff <- c("2017-06-11" = 0, setNames(day_eff, sub("^day", "", names(day_eff))))
mun[, L_adj := L_last - fifelse(L_missing, 0, day_eff[as.character(L_date)])]
# Three groups: the 744 concurrent municipalities of the main sample, on which
# the model is fitted; the other municipalities that elected a mayor that day
# (special-statute regions, Sardinia, municipalities outside the balanced
# sample), which keep their observed votes; and those to be predicted.
train_keys <- B[ref_id == "2022" & concurrent == 1, unique(key)]
dates <- mun[, .(municipalities = .N, electors = sum(e22), mean_turnout = weighted.mean(L_last, e22, na.rm = TRUE)),
             by = .(group = fifelse(key %in% train_keys, "Elected a mayor on 12 June 2022 (model data)",
                            fifelse(conc_all, "Elected a mayor on 12 June 2022 (not in the model data)",
                                    "Did not (predicted)")),
                    date = fifelse(L_missing, "unknown", as.character(L_date)))]
dates[, day_effect := fifelse(date == "unknown", NA_real_, day_eff[date])]
setorder(dates, group, date)
fwrite(dates, file.path(tabs, "bayes_last_mayoral_dates.csv"))
cat("\nLast mayoral election behind the predictor (turnout and day effect in %):\n")
print(dates[, .(group, date, municipalities, electors, turnout = pc(mean_turnout), day_effect = pc(day_effect))])

mun[, L_last := fifelse(L_missing, mean(L_last, na.rm = TRUE), L_last), by = cell]
mun[, L_adj := fifelse(L_missing, mean(L_adj[!L_missing]), L_adj), by = cell]
cat("Own last mayoral turnout known for", pc(mun[, sum(e22[!L_missing]) / sum(e22)]), "% of electors\n")

# =====================================================================
# 1. Where the mayoral election happened: bounds from observed counts
# =====================================================================
b1 <- B[ref_id == "2022" & concurrent == 1, .(municipalities = .N, electors = sum(electors), voters = sum(voters),
                                              yes = sum(yes), no = sum(no), decliners = sum(declined)), by = q]
b1[, `:=`(question = q22[q], turnout = voters / electors, mayoral_turnout = (voters + decliners) / electors,
          yes_share = yes / (yes + no), yes_if_decliners_no = yes / (yes + no + decliners),
          yes_if_decliners_yes = (yes + decliners) / (yes + no + decliners))]
fwrite(b1, file.path(tabs, "h4_bounds_concurrent.csv"))
cat("\n1. The 744 municipalities that elected a mayor (observed; % of valid votes)\n")
print(b1[, .(question, turnout = pc(turnout), `with decliners` = pc(mayoral_turnout), YES = pc(yes_share),
             `decliners all NO` = pc(yes_if_decliners_no), `decliners all YES` = pc(yes_if_decliners_yes))])

# =====================================================================
# 2. Everywhere: universal concurrency
# =====================================================================
# ---------------------------------------------------------------------
# The effects in each concurrent municipality, question by question: its own
# change since April 2016 minus the average change of the municipalities of
# its province without a mayoral election (elector-weighted). On average these
# give back our main estimate (they are the same comparison, one municipality
# at a time).
# ---------------------------------------------------------------------
ite_data <- function(qq) {
  d <- make_fd(B, attr, "2022", qq)
  for (v in c("dT", "dY", "dN"))
    d[, paste0("m_", v) := sum((conc == 0) * electors * get(v)) / sum((conc == 0) * electors), by = prov]
  # how precisely each province's comparison mean is known (standard error of
  # an elector-weighted mean): the model treats these means as fixed, and the
  # province effects absorb what they share within a province
  d[, se_m_dT := sqrt(sum((conc == 0) * electors^2 * (dT - m_dT)^2)) / sum((conc == 0) * electors), by = prov]
  dec <- B[ref_id == "2022" & q == qq & concurrent == 1, .(key, delta = declined / electors)]
  e <- merge(d[conc == 1, .(key, electors, iT = dT - m_dT, iY = dY - m_dY, iN = dN - m_dN, se_m_dT)], dec, by = "key")
  merge(e, mun[, .(key, prov, sizebin, cell, L_last, L_adj, T16, Tref)], by = "key")
}
e1 <- ite_data(1)
# The predictors: area x size, own last mayoral turnout (L = "L_last"; for
# check (f) L = "L_adj", adjusted for the election day), and referendum
# turnout (ref = "Tref", 2011 and December 2016; ref = "T16", April 2016, for
# check (e)). Turnouts are centred on the concurrent municipalities.
cL <- c(L_last = mean(e1$L_last), L_adj = mean(e1$L_adj))
centre <- c(Tref = mean(e1$Tref), T16 = mean(e1$T16))
ref_label <- c(Tref = "Referendum turnout, 2011 and Dec 2016", T16 = "Turnout, April 2016")
design <- function(dt, ref = "Tref", L = "L_last") {
  X <- cbind(model.matrix(~ 0 + cell, dt), dt[[L]] - cL[[L]], dt[[ref]] - centre[[ref]])
  colnames(X) <- c(levels(dt$cell), "Own last mayoral turnout", ref_label[[ref]])
  X
}

# The constraints every prediction must respect, applied to each simulated
# municipality in this order (eff columns: extra voters, extra YES, extra NO,
# decliners, all per elector; they are increments, added to the observed
# 2022 levels):
#   1. no negative increment: a mayoral election brings people, it never
#      removes them (each of the four is set to at least 0);
#   2. extra valid votes cannot exceed extra voters: if YES + NO > voters,
#      YES and NO are scaled down in proportion (the rest are blank/invalid);
#   3. turnout cannot exceed 98%: if observed turnout + extra voters +
#      decliners > 0.98, all four are scaled down in proportion.
# How often and how much they bind is reported in bayes_diagnostics.csv.
clean <- function(eff, T_obs) {
  eff[eff < 0] <- 0                                       # a mayoral election never removes voters
  v <- eff[, 2] + eff[, 3]; over <- v > eff[, 1]          # valid votes cannot exceed voters
  eff[over, 2:3] <- eff[over, 2:3] * (eff[over, 1] / v[over])
  room <- pmax(0.98 - T_obs, 0); tot <- eff[, 1] + eff[, 4]; over <- tot > room   # turnout at most 98%
  eff[over, ] <- eff[over, ] * (room[over] / tot[over])
  eff
}

# National turnout and YES shares from national vote totals
metrics <- function(V, Yv, Nv, Dd, ab) {
  c(turnout = (V + ab$V_ab) / ab$E_tot, turnout_dec = (V + Dd + ab$V_ab) / ab$E_tot,
    yes = (Yv + ab$Y_ab) / (Yv + Nv + ab$Y_ab + ab$N_ab),
    yes_dec_no = (Yv + ab$Y_ab) / (Yv + Nv + Dd + ab$Y_ab + ab$N_ab),
    yes_dec_yes = (Yv + Dd + ab$Y_ab) / (Yv + Nv + Dd + ab$Y_ab + ab$N_ab),
    decliners = Dd, voters = V + ab$V_ab)
}

# Everything the simulation needs about every municipality, for question qq
pred_setup <- function(qq, provs, ref = "Tref", L = "L_last") {
  m <- merge(mun, all22[q == qq, .(key, electors, voters, yes, no, declined)], by = "key")
  m[, T_obs := voters / electors]
  m[, pidx := match(prov, provs)]                         # provinces in the model
  newp <- unique(m$prov[is.na(m$pidx)])                   # provinces without concurrent municipalities
  m[is.na(pidx), pidx := length(provs) + match(prov, newp)]
  m[, dec_known := known & conc_all & !is.na(declined)]   # decliners observed
  list(m = m, X = design(m, ref, L), n_new = length(newp))
}

# ---------------------------------------------------------------------
# simulate(): from posterior draws to national results, draw by draw
#   variants: "Main model"; "Cities over 30,000 electors capped by own mayoral
#   turnout"; "Special-statute regions left as they were"
# ---------------------------------------------------------------------
simulate <- function(dr, ps, qq, variants = c("main", "cap", "special"), r30 = NULL) {
  m <- ps$m; X <- ps$X; E <- m$electors; ab <- abroad[q == qq]
  nd <- dim(dr$B)[1]; D <- 4; sz <- as.integer(m$sizebin)
  up <- !m$conc_all                                       # municipalities that would gain a mayoral election
  big <- up & m$sizebin == ">30k" & !m$L_missing
  cap_inc <- pmax(m$L_last * (1 - r30) - m$T_obs, 0)      # most extra voters a city's own mayoral turnout allows
  V0 <- sum(m$voters); Y0 <- sum(m$yes); N0 <- sum(m$no)
  out <- vector("list", nd); adj <- matrix(0, nd, 2); bind <- matrix(0, nd, 2)
  for (s in seq_len(nd)) {
    eff <- X %*% dr$B[s, , ]
    if (!is.null(dr$U)) {                                 # province effects (none in check (d))
      Unew <- matrix(rnorm(ps$n_new * D), ps$n_new, D) %*% chol(dr$Sig[s, , ])
      eff <- eff + rbind(dr$U[s, , ], Unew)[m$pidx, , drop = FALSE]
    }
    for (k in seq_len(dim(dr$Om)[2])) {                   # municipality noise, by size class
      ii <- which(sz == k)
      eff[ii, ] <- eff[ii, ] + matrix(rnorm(length(ii) * D), length(ii), D) %*% chol(dr$Om[s, k, , ])
    }
    raw <- eff; eff <- clean(eff, m$T_obs)
    # how much the constraints moved national turnout and decliners (share of all electors)
    adj[s, ] <- c(sum((eff[up, 1] - raw[up, 1]) * E[up]), sum((eff[up, 4] - raw[up, 4]) * E[up])) / ab$E_tot
    # share of the predicted electorate whose prediction a constraint changed at
    # all, and the same among cities of more than 30,000 electors
    hit <- rowSums(abs(eff - raw)) > 1e-12
    big_up <- up & m$sizebin == ">30k"
    bind[s, ] <- c(sum(E[up & hit]) / sum(E[up]), sum(E[big_up & hit]) / sum(E[big_up]))
    dec_conc <- ifelse(m$dec_known, m$declined, eff[, 4] * E)   # decliners where a mayor was elected
    res <- list()
    if ("main" %in% variants)
      res$main <- metrics(V0 + sum(eff[up, 1] * E[up]), Y0 + sum(eff[up, 2] * E[up]), N0 + sum(eff[up, 3] * E[up]),
                          sum(eff[up, 4] * E[up]) + sum(dec_conc[m$conc_all]), ab)
    if ("cap" %in% variants) {
      ec <- eff; b <- big & ec[, 1] > cap_inc
      ec[b, 1:3] <- ec[b, 1:3] * (cap_inc[b] / ec[b, 1]); ec[b, 4] <- m$L_last[b] * r30
      res$cap <- metrics(V0 + sum(ec[up, 1] * E[up]), Y0 + sum(ec[up, 2] * E[up]), N0 + sum(ec[up, 3] * E[up]),
                         sum(ec[up, 4] * E[up]) + sum(dec_conc[m$conc_all]), ab)
    }
    if ("special" %in% variants) {
      g <- up & m$known; kc <- m$conc_all & m$known
      res$special <- metrics(V0 + sum(eff[g, 1] * E[g]), Y0 + sum(eff[g, 2] * E[g]), N0 + sum(eff[g, 3] * E[g]),
                             sum(eff[g, 4] * E[g]) + sum(dec_conc[kc]), ab)
    }
    out[[s]] <- rbindlist(lapply(names(res), function(v) as.data.table(as.list(res[[v]]))[, variant := v]))[, draw := s]
  }
  o <- rbindlist(out)
  o[, chain := dr$chain[draw]]
  setattr(o, "constraint_change", colMeans(adj))
  setattr(o, "constraint_binds", colMeans(bind))
  o
}

summarise_draws <- function(o) {
  o[, .(turnout = median(turnout), turnout_lo = quantile(turnout, 0.025), turnout_hi = quantile(turnout, 0.975),
        p_quorum = mean(turnout > 0.5),
        yes = median(yes), yes_lo = quantile(yes, 0.025), yes_hi = quantile(yes, 0.975), p_yes = mean(yes > 0.5),
        p_pass = mean(turnout > 0.5 & yes > 0.5),
        turnout_dec = median(turnout_dec), turnout_dec_lo = quantile(turnout_dec, 0.025),
        turnout_dec_hi = quantile(turnout_dec, 0.975), p_quorum_dec = mean(turnout_dec > 0.5),
        yes_dec_no = median(yes_dec_no), yes_dec_no_lo = quantile(yes_dec_no, 0.025),
        yes_dec_no_hi = quantile(yes_dec_no, 0.975), p_pass_dec_no = mean(turnout_dec > 0.5 & yes_dec_no > 0.5),
        yes_dec_yes = median(yes_dec_yes), p_pass_dec_yes = mean(turnout_dec > 0.5 & yes_dec_yes > 0.5),
        decliners_million = median(decliners) / 1e6,
        decliners_needed_for_quorum = median(pmax(0.5 * E_tot - voters, 0) / decliners)), by = .(q, variant)]
}
variant_labels <- c(main = "Main model", cap = "Cities over 30,000 electors capped by their own mayoral turnout",
                    special = "Special-statute regions left as they were",
                    cells = "Simple version: average effects by area and size (bootstrap)",
                    noprov = "Same model without province effects",
                    april2016 = "April 2016 turnout as the referendum-turnout predictor",
                    april2016_noprov = "April 2016 turnout as the predictor, without province effects",
                    dateadj = "Own mayoral turnout adjusted for its election day")

# Posterior mean and 95% interval of every coefficient, and of the spread of
# province effects when the model has them (one table per model and question)
coef_table <- function(dr, xnames, qq, model) {
  outcomes <- c("Extra voters", "Extra YES", "Extra NO", "Decliners")
  ci <- function(x) c(mean = mean(x), lo = unname(quantile(x, 0.025)), hi = unname(quantile(x, 0.975)))
  rows <- rbindlist(lapply(1:4, function(j) {
    s <- t(apply(dr$B[, , j], 2, ci))
    data.table(effect = outcomes[j], predictor = xnames, mean = s[, "mean"], lo = s[, "lo"], hi = s[, "hi"])
  }))
  if (!is.null(dr$Sig)) {
    s <- t(sapply(1:4, function(j) ci(sqrt(dr$Sig[, j, j]))))
    rows <- rbind(rows, data.table(effect = outcomes, predictor = "SD of province effects",
                                   mean = s[, "mean"], lo = s[, "lo"], hi = s[, "hi"]))
  }
  cbind(data.table(model = model, q = qq, question = q22[qq]), rows)
}

# ---------------------------------------------------------------------
# Fit the model and simulate, question by question
# ---------------------------------------------------------------------
fits <- list(); draws <- list(); diag_rows <- list(); coef_rows <- list()
for (qq in 1:5) {
  cat(sprintf("\n2. Universal concurrency, %s: Gibbs sampler ...\n", q22[qq]))
  e <- if (qq == 1) e1 else ite_data(qq)
  Y <- as.matrix(e[, .(iT, iY, iN, delta)]); X <- design(e)
  stopifnot(!anyNA(Y), !anyNA(X))
  prov <- factor(e$prov)
  fit <- gibbs_effects(Y, X, prov, e$sizebin, s0 = S0, psi = PSI, iters = ITERS, burn = BURN, thin = THIN)
  dr <- stack_draws(fit)
  ps <- pred_setup(qq, levels(prov))
  r30 <- B[ref_id == "2022" & q == qq & concurrent == 1 & electors >= 30000, sum(declined) / sum(local_voters)]
  o <- simulate(dr, ps, qq, r30 = r30)
  Et <- abroad$E_tot[abroad$q == qq]
  o[, `:=`(q = qq, E_tot = Et)]
  draws[[qq]] <- o; fits[[qq]] <- list(e = e, X = X, Y = Y, prov = prov, dr = dr, ps = ps, r30 = r30)
  # convergence: every coefficient, the spread of provinces, and the national results
  cv <- rbind(t(sapply(seq_len(dim(dr$B)[2]), function(k) sapply(1:4, function(j) convergence(dr$B[, k, j], dr$chain)["rhat"]))))
  ess <- t(sapply(seq_len(dim(dr$B)[2]), function(k) sapply(1:4, function(j) convergence(dr$B[, k, j], dr$chain)["ess"])))
  om <- o[variant == "main"]
  ct <- convergence(om$turnout, om$chain); cy <- convergence(om$yes, om$chain)
  fitted_iT <- (X %*% apply(dr$B, 2:3, mean) + apply(dr$U, 2:3, mean)[as.integer(prov), ])[, 1]
  dv <- derived(make_fd(B, attr, "2022", qq), w = "electors")
  # share of the differences in the turnout effect between municipalities
  # explained by area x size alone, and by all the predictors (least squares)
  r2 <- function(Xm) 1 - sum(lm.fit(Xm, e$iT)$residuals^2) / sum((e$iT - mean(e$iT))^2)
  diag_rows[[qq]] <- data.table(q = qq, question = q22[qq], municipalities = nrow(e), provinces_in_model = nlevels(prov),
                                provinces_drawn = ps$n_new, draws = nrow(om), max_rhat_coefficients = max(cv),
                                min_ess_coefficients = min(ess), rhat_turnout = ct["rhat"], ess_turnout = ct["ess"],
                                rhat_yes = cy["rhat"], ess_yes = cy["ess"],
                                turnout_effect_regression = dv["pi"],
                                turnout_effect_data = e[, sum(electors * iT) / sum(electors)],
                                turnout_effect_model = sum(e$electors * fitted_iT) / sum(e$electors),
                                r2_turnout_effect_area_size = r2(X[, levels(e$cell)]),
                                r2_turnout_effect_predictors = r2(X),
                                constraints_change_turnout = attr(o, "constraint_change")[1],
                                constraints_change_decliners = attr(o, "constraint_change")[2],
                                constraints_bind_share_electors = attr(o, "constraint_binds")[1],
                                constraints_bind_share_electors_cities_30k = attr(o, "constraint_binds")[2],
                                comparison_mean_se_median = median(e$se_m_dT),
                                comparison_mean_se_max = max(e$se_m_dT),
                                refusal_rate_cities_over_30k = r30)
  coef_rows[[qq]] <- coef_table(dr, colnames(X), qq, variant_labels[["main"]])
  cat(sprintf("   R-hat (worst coefficient) %.3f | turnout effect: regression %s, model %s\n",
              max(cv), pc(dv["pi"]), pc(diag_rows[[qq]]$turnout_effect_model)))
}
bayes <- summarise_draws(rbindlist(draws))
# (h4_universal_concurrency.csv and the bayes_ tables are written after checks (d) and (e) below)

# ---------------------------------------------------------------------
# Check (a): the simple version. Average effects by area and size, no model,
# no province differences; uncertainty from resampling municipalities.
# ---------------------------------------------------------------------
cells_version <- function(qq) {
  d <- make_fd(B, attr, "2022", qq)
  d <- merge(d, B[ref_id == "2022" & q == qq & concurrent == 1, .(key, delta = declined / electors)], by = "key", all.x = TRUE)
  d[, cell := mun$cell[match(key, mun$key)]]
  m <- fits[[qq]]$ps$m; ab <- abroad[q == qq]; E <- m$electors; up <- !m$conc_all
  one <- function(dd) {
    for (v in c("dT", "dY", "dN"))
      dd[, paste0("m_", v) := sum((conc == 0) * electors * get(v)) / sum((conc == 0) * electors), by = prov]
    ce <- dd[conc == 1 & is.finite(m_dT), .(iT = sum(electors * (dT - m_dT)) / sum(electors),
                                           iY = sum(electors * (dY - m_dY)) / sum(electors),
                                           iN = sum(electors * (dN - m_dN)) / sum(electors),
                                           delta = sum(electors * delta) / sum(electors)), by = cell]
    eff <- clean(as.matrix(ce[match(m$cell, ce$cell), .(iT, iY, iN, delta)]), m$T_obs)
    dec_conc <- ifelse(m$dec_known, m$declined, eff[, 4] * E)
    metrics(sum(m$voters) + sum(eff[up, 1] * E[up]), sum(m$yes) + sum(eff[up, 2] * E[up]),
            sum(m$no) + sum(eff[up, 3] * E[up]), sum(eff[up, 4] * E[up]) + sum(dec_conc[m$conc_all]), ab)
  }
  pt <- one(copy(d))
  bt <- as.data.table(t(replicate(R_BOOT, one(d[sample(.N, .N, replace = TRUE)]))))
  Et <- ab$E_tot
  s <- summarise_draws(bt[, `:=`(q = qq, variant = "cells", E_tot = Et)])
  # central values from the full sample; intervals and shares from the bootstrap
  for (v in c("turnout", "yes", "turnout_dec", "yes_dec_no", "yes_dec_yes")) set(s, j = v, value = pt[[v]])
  s
}
cat("\nCheck (a): simple version by area and size ...\n")
bayes <- rbind(bayes, rbindlist(lapply(1:5, cells_version)), fill = TRUE)
bayes[, `:=`(question = q22[q], variant_label = variant_labels[variant])]
setcolorder(bayes, c("q", "question", "variant", "variant_label"))
setorder(bayes, q, variant)

cat("\n2. Universal concurrency, main model (posterior median, 95% interval; P = posterior probability)\n")
print(bayes[variant == "main", .(question,
  turnout = sprintf("%s [%s, %s]", pc(turnout), pc(turnout_lo), pc(turnout_hi)), `P(quorum)` = round(p_quorum, 2),
  YES = sprintf("%s [%s, %s]", pc(yes), pc(yes_lo), pc(yes_hi)), `P(YES wins)` = round(p_yes, 2),
  `turnout with decliners` = pc(turnout_dec), `YES, decliners NO` = pc(yes_dec_no),
  `P(pass, decliners NO)` = round(p_pass_dec_no, 2), `YES, decliners YES` = pc(yes_dec_yes))])

# ---------------------------------------------------------------------
# Check: the prior. How much provinces may differ (s0), tighter and looser,
# for the closest call (question 1)
# ---------------------------------------------------------------------
cat("\nPrior check (question 1) ...\n")
f1 <- fits[[1]]
prior_rows <- rbindlist(lapply(c(0.02, 0.05, 0.10), function(s0) {
  dr <- if (s0 == S0) f1$dr else stack_draws(gibbs_effects(f1$Y, f1$X, f1$prov, f1$e$sizebin, s0 = s0, psi = PSI,
                                                            iters = ITERS, burn = BURN, thin = THIN))
  o <- if (s0 == S0) draws[[1]][variant == "main"] else simulate(dr, f1$ps, 1, variants = "main", r30 = f1$r30)
  o[, `:=`(q = 1L, E_tot = abroad$E_tot[abroad$q == 1])]
  cbind(data.table(s0 = s0, sd_province_turnout_effect = mean(sqrt(dr$Sig[, 1, 1]))),
        summarise_draws(o)[, .(turnout, p_quorum, yes, p_yes, turnout_dec, yes_dec_no, p_pass_dec_no)])
}))
fwrite(prior_rows, file.path(tabs, "bayes_prior_sensitivity.csv"))
print(prior_rows, digits = 3)

# ---------------------------------------------------------------------
# Check: the same model in Stan (question 1)
# ---------------------------------------------------------------------
cat("\nStan check (question 1) ...\n")
stan_rows <- if (identical(Sys.getenv("NOSTAN"), "1")) NULL else tryCatch({
  suppressPackageStartupMessages(library(cmdstanr))
  mod <- cmdstan_model(file.path("stan", "effects_model.stan"), dir = tempdir(), quiet = TRUE)
  o_s <- order(as.integer(f1$e$sizebin))                 # Stan wants the rows sorted by size class
  len <- as.integer(table(factor(f1$e$sizebin, levels = sizes)))
  sd1 <- list(N = nrow(f1$Y), K = ncol(f1$X), D = 4L, P = nlevels(f1$prov), S = 5L,
              X = f1$X[o_s, ], y = f1$Y[o_s, ], prov = as.integer(f1$prov)[o_s],
              start = c(1L, 1L + cumsum(len)[-length(len)]), len = len, s0 = S0, psi = PSI, nu0 = 6)
  sf <- mod$sample(data = sd1, chains = 4, parallel_chains = 4, iter_warmup = 1000, iter_sampling = 1000,
                   seed = 20261104, refresh = 0, show_messages = FALSE, show_exceptions = FALSE)
  ds <- stan_to_draws(sf, ncol(f1$X), 4L, nlevels(f1$prov), 5L)
  os <- simulate(ds, f1$ps, 1, variants = "main", r30 = f1$r30)
  os[, `:=`(q = 1L, E_tot = abroad$E_tot[abroad$q == 1])]
  sg <- summarise_draws(draws[[1]][variant == "main"]); ss <- summarise_draws(os)
  dgn <- sf$diagnostic_summary(quiet = TRUE)
  smy <- as.data.table(sf$summary(c("B", "Sigma")))
  pick <- function(dr, f) c(f(dr$B[, ncol(f1$X) - 1, 1]), f(dr$B[, ncol(f1$X), 1]), f(sqrt(dr$Sig[, 1, 1])))
  data.table(quantity = c("Effect of own mayoral turnout on extra voters",
                          "Effect of referendum turnout (2011, Dec 2016) on extra voters",
                          "SD of province effects, extra voters", "National turnout (median)", "P(quorum)",
                          "National YES share (median)", "YES share, decliners all NO (median)", "P(pass, decliners all NO)"),
             gibbs = c(pick(f1$dr, mean), sg$turnout, sg$p_quorum, sg$yes, sg$yes_dec_no, sg$p_pass_dec_no),
             stan = c(pick(ds, mean), ss$turnout, ss$p_quorum, ss$yes, ss$yes_dec_no, ss$p_pass_dec_no),
             stan_max_rhat = max(smy$rhat, na.rm = TRUE), stan_min_ess_bulk = min(smy$ess_bulk, na.rm = TRUE),
             stan_divergences = sum(dgn$num_divergent))
}, error = function(err) { message("Stan check failed: ", conditionMessage(err)); NULL })
if (!is.null(stan_rows)) { fwrite(stan_rows, file.path(tabs, "bayes_gibbs_vs_stan.csv")); print(stan_rows, digits = 4) }

# ---------------------------------------------------------------------
# Checks (d) and (e): two other versions of the model, refitted from scratch.
#  (d) The same model WITHOUT province effects: every municipality is
#      predicted from its area, size and turnouts only, with no partial
#      pooling across provinces, and the 23 provinces without a concurrent
#      municipality are treated like all the others. The difference from the
#      main model is what the province layer adds.
#  (e) The earlier version, with April 2016 turnout as the referendum-turnout
#      predictor, with and without province effects. Its slope is inflated by
#      regression to the mean (see part 0), most of all when municipalities
#      are compared within their province, so it changes a lot when the
#      province effects are dropped; the slope of the 2011 and December 2016
#      average hardly changes.
#  (f) Own mayoral turnout adjusted for its election day (see part 0).
# They start from their own seed, so their numbers do not depend on whether
# the Stan check ran.
# ---------------------------------------------------------------------
cat("\nChecks (d) to (f): without province effects; April 2016 turnout; election-day adjustment ...\n")
set.seed(20261104)
versions <- list(noprov = list(ref = "Tref", provinces = FALSE, L = "L_last"),
                 april2016 = list(ref = "T16", provinces = TRUE, L = "L_last"),
                 april2016_noprov = list(ref = "T16", provinces = FALSE, L = "L_last"),
                 dateadj = list(ref = "Tref", provinces = TRUE, L = "L_adj"))
alt_rows <- list(); alt_diag <- list(); alt_coef <- list()
for (qq in 1:5) {
  f <- fits[[qq]]; dq <- list(q = qq)
  for (v in names(versions)) {
    ref <- versions[[v]]$ref; Lv <- versions[[v]]$L
    Xv <- design(f$e, ref, Lv)
    drv <- stack_draws(gibbs_effects(f$Y, Xv, f$prov, f$e$sizebin, s0 = S0, psi = PSI, iters = ITERS, burn = BURN,
                                     thin = THIN, provinces = versions[[v]]$provinces))
    psv <- if (ref == "Tref" && Lv == "L_last") f$ps else pred_setup(qq, levels(f$prov), ref, Lv)
    ov <- simulate(drv, psv, qq, variants = "main", r30 = f$r30)
    ov[, `:=`(variant = v, q = qq, E_tot = abroad$E_tot[abroad$q == qq])]
    ct <- convergence(ov$turnout, ov$chain)
    dq[[paste0(v, "_rhat_turnout")]] <- unname(ct["rhat"]); dq[[paste0(v, "_ess_turnout")]] <- unname(ct["ess"])
    alt_rows[[length(alt_rows) + 1]] <- summarise_draws(ov)
    alt_coef[[length(alt_coef) + 1]] <- coef_table(drv, colnames(Xv), qq, variant_labels[[v]])
  }
  alt_diag[[qq]] <- as.data.table(dq)
}
bayes <- rbind(bayes, rbindlist(alt_rows), fill = TRUE)
bayes[, `:=`(question = q22[q], variant_label = variant_labels[variant])]
setcolorder(bayes, c("q", "question", "variant", "variant_label"))
setorder(bayes, q, variant)
fwrite(bayes, file.path(tabs, "h4_universal_concurrency.csv"))
fwrite(merge(rbindlist(diag_rows), rbindlist(alt_diag), by = "q"), file.path(tabs, "bayes_diagnostics.csv"))
fwrite(rbind(rbindlist(coef_rows), rbindlist(alt_coef)), file.path(tabs, "bayes_coefficients.csv"))
cat("\nSlope of referendum turnout on extra voters (posterior mean), question 1:\n")
print(rbind(rbindlist(coef_rows), rbindlist(alt_coef))[q == 1 & effect == "Extra voters" &
        grepl("^Referendum turnout|^Turnout, April", predictor), .(model, predictor, mean, lo, hi)], digits = 3)

cat("\nAll versions, question 1 and question 3:\n")
print(bayes[q %in% c(1, 3), .(question, variant, turnout = sprintf("%s [%s, %s]", pc(turnout), pc(turnout_lo), pc(turnout_hi)),
                              `P(quorum)` = round(p_quorum, 2), YES = pc(yes), `turnout dec` = pc(turnout_dec),
                              `YES dec NO` = pc(yes_dec_no), `P(pass, dec NO)` = round(p_pass_dec_no, 2))])

# =====================================================================
# 3. Full turnout: the breakdown value
# =====================================================================
# If every elector had voted: the YES share among the votes of those who
# stayed home at which YES and NO tie. They are assumed to cast valid votes at
# the compliers' rate (blank ballots are common among compliers); the second
# version assumes they all cast valid votes.
ft <- rbindlist(lapply(1:5, function(qq) {
  dv <- derived(make_fd(B, attr, "2022", qq), w = "electors")
  n <- nat[q == qq]; A <- n$E - n$V; r <- unname(dv["valid_rate"]); th <- unname(dv["thetaC"])
  data.table(q = qq, question = q22[qq], turnout = n$V / n$E, yes_share = n$Y / (n$Y + n$N),
             stayed_home_million = A / 1e6, complier_yes = th, complier_valid_rate = r,
             breakdown = (0.5 * (n$Y + n$N + r * A) - n$Y) / (r * A),
             breakdown_all_valid = (0.5 * (n$Y + n$N + A) - n$Y) / A,
             yes_if_all_voted_like_compliers = (n$Y + th * r * A) / (n$Y + n$N + r * A))
}))
fwrite(ft, file.path(tabs, "h4_full_turnout.csv"))
cat("\n3. Full turnout: YES loses only if those who stayed home were less favourable to YES than this\n")
print(ft[, .(question, `actual YES` = pc(yes_share), breakdown = pc(breakdown), `compliers' YES` = pc(complier_yes),
             `YES if all voted like compliers` = pc(yes_if_all_voted_like_compliers))])

# =====================================================================
# 4. Figure 3
# =====================================================================
act <- nat[, .(q, turnout = V / E, yes = Y / (Y + N))]
mv <- bayes[variant == "main"]
labs_a <- c("Actual vote", "Every municipality elects a mayor,\ndecliners stay away",
            "Every municipality elects a mayor,\ndecliners take the ballot")
ta <- data.table(lab = factor(labs_a, levels = rev(labs_a)), who = c("Actual vote", "Model", "Model"),
                 est = c(act[q == 1, turnout], mv[q == 1, turnout], mv[q == 1, turnout_dec]),
                 lo = c(NA, mv[q == 1, turnout_lo], mv[q == 1, turnout_dec_lo]),
                 hi = c(NA, mv[q == 1, turnout_hi], mv[q == 1, turnout_dec_hi]),
                 p = c(NA, mv[q == 1, p_quorum], mv[q == 1, p_quorum_dec]))
pA <- ggplot(ta, aes(y = lab)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.4) +
  geom_errorbar(aes(xmin = 100 * lo, xmax = 100 * hi), width = 0, orientation = "y", colour = col_blue,
                linewidth = 0.6, na.rm = TRUE) +
  geom_point(aes(x = 100 * est, colour = who, shape = who), size = 2.3) +
  annotate("text", x = 51.5, y = 3.5, label = "quorum", size = 2.6, colour = ink_soft, hjust = 0, vjust = 0,
           family = "sans") +
  # probability that turnout passes 50%; the labels start just right of the
  # quorum line, so the line never crosses them
  # (a share of simulation draws: never printed as exactly 0 or 1)
  geom_text(aes(x = 51.5, label = ifelse(is.na(p), "",
                                          ifelse(p >= 0.995, "P(quorum) > 0.99",
                                                 ifelse(p < 0.005, "P(quorum) < 0.01",
                                                        sprintf("P(quorum) = %.2f", p))))),
            nudge_y = 0.32, hjust = 0, size = 2.5, colour = ink_soft, family = "sans") +
  scale_colour_manual(values = c("Actual vote" = col_orange, "Model" = col_blue), guide = "none") +
  scale_shape_manual(values = c("Actual vote" = 18, "Model" = 16), guide = "none") +
  scale_x_continuous(limits = c(0, 85), breaks = seq(0, 80, 20)) +
  coord_cartesian(clip = "off") +
  labs(title = "A. Turnout (question 1)", x = "% of all electors, Italy and abroad", y = NULL)
yb <- merge(mv[, .(q, yes, yes_lo, yes_hi, lo_b = yes_dec_no, hi_b = yes_dec_yes)], act[, .(q, actual = yes)], by = "q")
yb[, question := factor(q22[q], levels = rev(q22))]
pB <- ggplot(yb, aes(y = question)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.4) +
  geom_segment(aes(x = 100 * lo_b, xend = 100 * hi_b, yend = question,
                   colour = "If decliners had voted: all NO to all YES"), linewidth = 3.4) +
  geom_errorbar(aes(xmin = 100 * yes_lo, xmax = 100 * yes_hi), width = 0, orientation = "y", colour = col_blue,
                linewidth = 0.6) +
  geom_point(aes(x = 100 * yes, shape = "Every municipality elects a mayor (95% interval)"), colour = col_blue, size = 2.3) +
  geom_point(aes(x = 100 * actual, shape = "Actual vote"), colour = col_orange, size = 2.3) +
  scale_colour_manual(values = c("If decliners had voted: all NO to all YES" = col_grey), name = NULL) +
  scale_shape_manual(values = c("Every municipality elects a mayor (95% interval)" = 16, "Actual vote" = 18), name = NULL) +
  scale_x_continuous(limits = c(35, 80), breaks = seq(40, 80, 10)) +
  labs(title = "B. YES share by question", x = "% of valid votes", y = NULL) +
  guides(shape = guide_legend(order = 1, override.aes = list(colour = c(col_orange, col_blue))),
         colour = guide_legend(order = 2))
save_fig(pA + pB + plot_layout(widths = c(1, 1.15), guides = "collect") & theme(legend.position = "bottom"),
         "fig3_outcome", width = 7.2, height = 3.3)

cat(sprintf("\nDone in %.1f minutes: tables in output/tables/, Figure 3 in output/figures/\n",
            as.numeric(difftime(Sys.time(), t_start, units = "mins"))))
