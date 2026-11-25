# =====================================================================
#  make_tables.R -- writes the LaTeX tables of the report and of the SI
#  Appendix straight from the result files in output/tables/, so that no
#  number is typed by hand.
#
#  Run from paper/report/:   Rscript make_tables.R
#  Output: tables/*.tex (tabular environments; captions live in the .tex files)
#  Published with the report (from 25 Nov 2026).
# =====================================================================
suppressPackageStartupMessages(library(data.table))
src <- normalizePath(file.path("..", "..", "output", "tables"))
out <- "tables"; dir.create(out, showWarnings = FALSE)
rd <- function(f) fread(file.path(src, f))

# ---- formatting helpers ---------------------------------------------
mn  <- function(s) gsub("-", "\\textminus{}", s, fixed = TRUE)          # proper minus sign
f   <- function(x, d = 1) ifelse(is.na(x), "", mn(formatC(x, format = "f", digits = d)))
p   <- function(x, d = 1) f(100 * x, d)                                   # share -> percent
ps  <- function(x, d = 1) ifelse(is.na(x), "", paste0("(", p(x, d), ")")) # standard error
iv  <- function(lo, hi, d = 1) sprintf("[%s, %s]", p(lo, d), p(hi, d))
sgn <- function(x, d = 1) ifelse(x > 0, paste0("+", p(x, d)), p(x, d))   # signed points
n0  <- function(x) formatC(x, format = "d", big.mark = ",")
# probabilities from simulation draws: rounded, never printed as exactly 0 or 1
pr  <- function(x) ifelse(x >= 0.995, "$>$0.99", ifelse(x < 0.005, "$<$0.01", formatC(x, format = "f", digits = 2)))
pr3 <- function(x) ifelse(x >= 0.9995, "$>$0.999", ifelse(x < 0.0005, "$<$0.001", formatC(x, format = "f", digits = 3)))
esc <- function(s) {
  s <- gsub("(?<!\\\\)%", "\\\\%", s, perl = TRUE)                       # a bare % would start a LaTeX comment
  gsub("(?<=[0-9])-(?=[0-9])", "--", s, perl = TRUE)                     # ranges (10-30k, 20-21 Sep) take an en dash
}
row <- function(...) paste0(paste(esc(c(...)), collapse = " & "), " \\\\")
save <- function(lines, name) writeLines(lines, file.path(out, paste0(name, ".tex")))
tab <- function(spec, body, head) c(sprintf("\\begin{tabular*}{\\linewidth}{@{\\extracolsep{\\fill}}%s@{}}", spec),
                                    "\\toprule", head, "\\midrule", body, "\\bottomrule", "\\end{tabular*}")

# =====================================================================
# Table 1 (main text): compliers and regular voters, 2022 and 2020
# =====================================================================
me <- rd("main_estimates.csv")
ols <- rd("ols_vs_iv.csv")                     # the same regression without the instrument
me <- merge(me, ols[, .(id, weighting, ols_same, ols_same_se)], by = c("id", "weighting"), all.x = TRUE, sort = FALSE)
cols <- list(me[id == "2022_pooled" & weighting == "weighted"], me[id == "2022_pooled" & weighting == "unweighted"],
             me[id == "2020" & weighting == "weighted"],        me[id == "2020" & weighting == "unweighted"])
g <- function(fn) sapply(cols, fn)
es <- function(x, s, signed = FALSE) paste(if (signed) sgn(x) else p(x), ps(s))   # estimate (s.e.)
# Full page width, at the top of a page: estimate and standard error on one line.
body1 <- c(
  row("Concurrent municipalities", g(function(r) n0(r$n_treated))),
  row("Complier share $\\pi$ (points)", g(function(r) es(r$pi, r$pi_se))),
  row("YES share of compliers $\\theta_C$ (\\%)", g(function(r) es(r$thetaC, r$thetaC_se))),
  row("YES share of regular voters $\\theta_A$ (\\%)", g(function(r) es(r$thetaA, r$thetaA_se))),
  row("Gap $\\theta_C-\\theta_A$ (points)", g(function(r) es(r$gap, r$gap_se, signed = TRUE))),
  row("\\quad 95\\% interval of the gap", g(function(r) iv(r$gap_lo, r$gap_hi))),
  row("YES share of all compliers' ballots (\\%)", g(function(r) p(r$yes_of_compliers))),
  row("Compliers casting a blank or invalid ballot (\\%)", g(function(r) p(r$bi_share))),
  row("First-stage $F$", g(function(r) n0(round(r$F)))),
  row("\\addlinespace YES per extra valid vote by OLS, not instrumented (\\%)", g(function(r) es(r$ols_same, r$ols_same_se))))
head1 <- c("& \\multicolumn{2}{c}{June 2022 (quorum)} & \\multicolumn{2}{c}{September 2020 (no quorum)} \\\\",
           "\\cmidrule(lr){2-3}\\cmidrule(l){4-5}",
           row("", "Elector-weighted", "Unweighted", "Elector-weighted", "Unweighted"))
save(tab("lrrrr", body1, head1), "table1")
qc <- rd("quorum_contrast.csv")[stat == "difference"]
save(sprintf("%s points (s.e.\\ %s) elector-weighted and %s (s.e.\\ %s) unweighted",
             p(qc[weighting == "weighted", est]), p(qc[weighting == "weighted", se]),
             p(qc[weighting == "unweighted", est]), p(qc[weighting == "unweighted", se])), "table1_contrast")

# =====================================================================
# SI tables
# =====================================================================
# --- S2: the eight referendums ----------------------------------------
ro <- rd("referendums_overview.csv")
lab_ref <- c("2009" = "21 Jun 2009", "2011" = "12 Jun 2011", "2016A" = "17 Apr 2016", "2016D" = "4 Dec 2016",
             "2020" = "20 Sep 2020", "2022" = "12 Jun 2022", "2025" = "8 Jun 2025", "2026" = "22 Mar 2026")
body <- ro[, row(lab_ref[as.character(ref_id)], kind, ifelse(quorum, "yes", "no"), questions,
                 n0(electors_italy), p(turnout_italy), p(yes_share_italy), n0(concurrent_ordinary),
                 n0(municipalities_main), n0(concurrent_main)), by = ref_id]$V1
save(tab("llcrrrrrrr", body, row("Date", "Kind", "Quorum", "Q.", "Electors", "Turnout", "YES",
                                 "Conc.", "Main", "Conc.\\ (main)")), "s_referendums")

# --- S3: balance ------------------------------------------------------
bal <- function(fn, name) {
  b <- rd(fn)
  isshare <- !b$var %in% c("loge", "linc21", "linc19", "ldens", "altitude")
  fm <- function(x, s) ifelse(s, p(x), f(x, 2))
  body <- sapply(seq_len(nrow(b)), function(i) with(b[i], row(label, fm(mean_t, isshare[i]), fm(mean_c, isshare[i]),
                 f(std_diff, 2), paste(fm(within, isshare[i]), ifelse(isshare[i], ps(within_se), paste0("(", f(within_se, 2), ")"))))))
  save(tab("lrrrr", body, row("Characteristic", "Concurrent", "Other", "Std.\\ diff.", "Within province (s.e.)")), name)
}
bal("balance_2022.csv", "s_balance22"); bal("balance_2020.csv", "s_balance20")

# --- S4: joint tests of the pretests ----------------------------------
pt <- rd("event_study_pretests.csv")
olab <- c(turnout = "Turnout", yes_share = "YES share of valid votes", yes_pe = "YES votes per elector")
body <- pt[, row(ifelse(group == "conc22", "June 2022", "Sep.\\ 2020"), weighting, olab[outcome], pretests,
                 p(largest_abs_pretest, 2), f(F, 2), f(p, 3)), by = seq_len(nrow(pt))]$V1
save(tab("lllrrrr", body, row("Group", "Weighting", "Outcome", "Pretests", "Largest (points)", "$F$", "$p$")), "s_pretests")

# --- S5: question by question -----------------------------------------
qq <- me[grepl("^2022_[1-5]$", id)]
qlab <- c("2022_1" = "Q1 Severino law", "2022_2" = "Q2 Pre-trial detention", "2022_3" = "Q3 Separation of functions",
          "2022_4" = "Q4 Judicial councils", "2022_5" = "Q5 CSM candidacies")
sq <- rd("shortfall_by_question_2022.csv")
qq[, q := as.integer(sub("2022_", "", id))]
qq <- merge(qq, sq[, .(q, shortfall)], by = "q", sort = FALSE)
body <- qq[order(id, -rank(weighting)), row(qlab[id], ifelse(weighting == "weighted", "W", "U"), p(pi), p(thetaC),
           p(thetaA), paste(sgn(gap), ps(gap_se)), p(bi_share), ifelse(weighting == "weighted", p(shortfall, 2), "")),
           by = seq_len(nrow(qq))]$V1
save(tab("llrrrrrr", body, row("Question", "", "$\\pi$", "$\\theta_C$", "$\\theta_A$", "Gap (s.e.)", "Blank or invalid", "Shortfall")), "s_questions")

# --- OLS against 2SLS ---------------------------------------------------
olab2 <- c(qlab, "2022_pooled" = "June 2022, five questions pooled", "2020" = "September 2020 (no quorum)")
ols <- ols[order(match(id, c("2022_pooled", paste0("2022_", 1:5), "2020")), -rank(weighting))]
body <- ols[, row(olab2[id], ifelse(weighting == "weighted", "W", "U"), paste(p(iv), ps(iv_se)),
                  paste(p(ols_same), ps(ols_same_se)), paste(p(ols_other), ps(ols_other_se)),
                  paste(p(ols_levels), ps(ols_levels_se))), by = seq_len(nrow(ols))]$V1
save(tab("llrrrr", body, row("Referendum", "", "2SLS share", "OLS slope, same", "OLS slope, no mayor", "OLS slope, levels")), "s_ols")

# --- mayoral against European turnout -------------------------------------
mv <- rd("mayoral_vs_european_turnout.csv")
body <- mv[, row(area, n0(municipalities), p(mayoral_2022), p(european_2019), sgn(mayoral_2022 - european_2019),
                 p(referendum_2016A), p(referendum_2022)), by = area]$V1
save(tab("lrrrrrr", body, row("Area", "Mun.", "Mayoral 2022", "European 2019", "Difference", "Ref.\\ Apr 2016", "Ref.\\ Jun 2022")), "s_mayeu")

# --- S6/S7: robustness ------------------------------------------------
robtab <- function(fn, name) {
  r <- rd(fn); r[, spec := factor(spec, levels = unique(spec))]
  w <- dcast(r, spec ~ weighting, value.var = c("n", "n_treated", "pi", "gap", "gap_se"))
  body <- w[, row(as.character(spec), n0(n_weighted), n0(n_treated_weighted), p(pi_weighted),
                  paste(sgn(gap_weighted), ps(gap_se_weighted)), paste(sgn(gap_unweighted), ps(gap_se_unweighted))),
            by = spec]$V1
  save(tab("lrrrrr", body, row("Specification", "$N$", "Conc.", "$\\pi$ (W)", "Gap, W (s.e.)", "Gap, U (s.e.)")), name)
}
robtab("robustness_2022.csv", "s_robust22"); robtab("robustness_2020.csv", "s_robust20")

# --- S8: sensitivity to pre-existing differences ----------------------
se <- rd("sensitivity_pretests.csv")
w <- dcast(se, case ~ weighting, value.var = c("thetaC", "thetaA", "gap"))
w <- w[match(unique(se$case), case)]
body <- w[, row(case, p(thetaC_weighted), p(thetaA_weighted), sgn(gap_weighted), sgn(gap_unweighted)), by = case]$V1
save(tab("lrrrr", body, row("Case", "$\\theta_C$ (W)", "$\\theta_A$ (W)", "Gap (W)", "Gap (U)")), "s_sensitivity")

# --- S9: groups of municipalities -------------------------------------
he <- rd("heterogeneity_2022.csv"); he[, spec := factor(spec, levels = unique(spec))]
w <- dcast(he, spec ~ weighting, value.var = c("n", "n_treated", "pi", "thetaC", "thetaA", "gap", "gap_se"))
body <- w[, row(as.character(spec), n0(n_weighted), n0(n_treated_weighted), p(pi_weighted), p(thetaC_weighted),
                p(thetaA_weighted), paste(sgn(gap_weighted), ps(gap_se_weighted)), paste(sgn(gap_unweighted), ps(gap_se_unweighted))),
          by = spec]$V1
save(tab("lrrrrrrr", body, row("Group", "$N$", "Conc.", "$\\pi$", "$\\theta_C$", "$\\theta_A$", "Gap, W (s.e.)", "Gap, U (s.e.)")), "s_groups")

# --- S10: who declines --------------------------------------------------
wd <- rd("who_declines_2022.csv"); wd[, characteristic := factor(characteristic, levels = unique(characteristic))]
w <- dcast(wd, characteristic ~ weighting, value.var = c("coef", "se"))
body <- w[, row(as.character(characteristic), paste(p(coef_weighted), ps(se_weighted)),
                paste(p(coef_unweighted), ps(se_unweighted))), by = characteristic]$V1
save(c(tab("lrr", body, row("Characteristic (standardized)", "Weighted by mayoral voters", "Unweighted")),
       sprintf("%% n = %s municipalities; within-province R2: W %s, U %s", wd$n[1],
               f(wd[weighting == "weighted", within_r2][1], 2), f(wd[weighting == "unweighted", within_r2][1], 2))), "s_who_declines")

# --- S11: ballot refusal, all episodes, and by electors abroad ----------
br <- rd("ballot_refusal.csv")
body <- br[, row(referendum, ifelse(quorum, "yes", "no"), local_election, n0(municipalities), n0(local_voters),
                 n0(declined), paste(p(declined_share), iv(lo, hi)), p(median_municipality),
                 sprintf("%s (%s)", n0(municipalities_negative), mn(n0(negative_total)))), by = id]$V1
save(tab("lllrrrrrr", body, row("Referendum", "Q.", "Local election", "Mun.", "Local voters", "Shortfall",
                                "\\% [95\\% int.]", "Median", "Neg.")), "s_refusal")
ab <- rd("ballot_refusal_by_electors_abroad.csv")
body <- ab[, row(referendum, quarter, n0(municipalities), p(abroad_share), n0(local_voters), p(declined_share, 2)), by = seq_len(nrow(ab))]$V1
save(tab("llrrrr", body, row("Referendum", "Quarter of electors abroad", "Mun.", "Abroad (\\%)", "Local voters", "Shortfall (\\%)")), "s_abroad")

# --- S12: the other quorum referendums ----------------------------------
oq <- rd("other_quorum_referendums.csv"); oq[, spec := factor(spec, levels = unique(spec))]
w <- dcast(oq, spec ~ weighting, value.var = c("n", "n_treated", "pi", "thetaC", "thetaA", "gap", "gap_se"))
body <- w[, row(as.character(spec), n0(n_treated_weighted), p(pi_weighted), p(thetaC_weighted), p(thetaA_weighted),
                paste(sgn(gap_weighted), ps(gap_se_weighted)), paste(sgn(gap_unweighted), ps(gap_se_unweighted))), by = spec]$V1
save(tab("lrrrrrr", body, row("Referendum and local election", "Conc.", "$\\pi$", "$\\theta_C$", "$\\theta_A$", "Gap, W (s.e.)", "Gap, U (s.e.)")), "s_other")

# --- S13: replication of Armillei and Cavallotti -------------------------
t2 <- rd("replication_ac_table2.csv")
body <- t2[, row(label, paste(p(ac_est, 2), ps(ac_se, 2)), paste(p(ours_all, 2), ps(ours_all_se, 2)),
                 paste(p(ours_ordinary, 2), ps(ours_ordinary_se, 2))), by = outcome]$V1
save(tab("lrrr", body, row("Outcome (points)", "Their Table 2", "Ours, all Italy", "Ours, ordinary statute")), "s_ac_table2")
pl <- rd("replication_ac_placebo.csv")
body <- pl[, row(referendum, ifelse(outcome == "turnout", "Turnout", "YES share"), paste(p(all, 2), ps(all_se, 2)),
                 paste(p(ordinary, 2), ps(ordinary_se, 2))), by = seq_len(nrow(pl))]$V1
save(tab("llrr", body, row("Placebo referendum", "Outcome", "All Italy", "Ordinary statute")), "s_ac_placebo")
bridge <- rd("replication_ac_bridge.csv")
body <- bridge[, row(sample, specification, n0(concurrent), paste(p(turnout), ps(turnout_se)), paste(p(yes_share), ps(yes_share_se)),
                     paste(sgn(gap), ps(gap_se))), by = seq_len(nrow(bridge))]$V1
save(tab("llrrrr", body, row("Sample", "Specification", "Conc.", "Turnout (s.e.)", "YES share (s.e.)", "Gap (s.e.)")), "s_ac_bridge")

# --- S14: would the referendums have passed? ------------------------------
bc <- rd("h4_bounds_concurrent.csv")
body <- bc[, row(question, p(turnout), p(mayoral_turnout), p(yes_share), p(yes_if_decliners_no), p(yes_if_decliners_yes)), by = q]$V1
save(tab("lrrrrr", body, row("Question", "Turnout", "With decliners", "YES (valid)", "Decliners all NO", "Decliners all YES")), "s_bounds")
uc <- rd("h4_universal_concurrency.csv")
vord <- c("main", "dateadj", "noprov", "cap", "cells", "special", "april2016", "april2016_noprov")
uc <- uc[order(match(variant, vord), q)]
body <- uc[, row(ifelse(q == 1, variant_label, ""), sub(" .*", "", question), paste(p(turnout), iv(turnout_lo, turnout_hi)), pr(p_quorum),
                 p(yes), pr(p_yes), p(turnout_dec), p(yes_dec_no), pr(p_pass_dec_no)), by = seq_len(nrow(uc))]$V1
save(tab(">{\\raggedright\\arraybackslash}p{3.4cm}lrrrrrrr", body, row("Version", "Q", "Turnout [95\\% int.]", "P(quorum)", "YES", "P(YES)", "Turnout, decl.", "YES, decl.\\ NO", "P(pass)")), "s_universal")
ft <- rd("h4_full_turnout.csv")
body <- ft[, row(question, p(turnout), p(yes_share), f(stayed_home_million, 1), p(complier_yes), p(complier_valid_rate),
                 p(breakdown), p(breakdown_all_valid)), by = q]$V1
save(tab("lrrrrrrr", body, row("Question", "Turnout", "YES", "Stayed home (m)", "$\\theta_C$", "Valid rate", "Breakdown", "All valid")), "s_fullturnout")

# --- S15: the Bayesian model ------------------------------------------------
bco <- rd("bayes_coefficients.csv")[model == "Main model" & q == 1]
bco[, effect := factor(effect, levels = c("Extra voters", "Extra YES", "Extra NO", "Decliners"))]
w <- dcast(bco, predictor ~ effect, value.var = "mean")
lo <- dcast(bco, predictor ~ effect, value.var = "lo"); hi <- dcast(bco, predictor ~ effect, value.var = "hi")
ordp <- unique(bco$predictor)
cell <- function(m, l, h) sprintf("%s {\\scriptsize[%s, %s]}", f(m, 3), f(l, 3), f(h, 3))
body <- sapply(ordp, function(pp) {
  i <- match(pp, w$predictor)
  row(pp, sapply(levels(bco$effect), function(e) cell(w[[e]][i], lo[[e]][i], hi[[e]][i])))
})
save(tab("lrrrr", body, row("Predictor", "Extra voters", "Extra YES", "Extra NO", "Decliners")), "s_bayes_coef")
bd <- rd("bayes_diagnostics.csv")
body <- bd[, row(question, f(max_rhat_coefficients, 3), n0(round(min_ess_coefficients)), f(rhat_turnout, 3), n0(round(ess_turnout)),
                 p(r2_turnout_effect_area_size), p(r2_turnout_effect_predictors), p(turnout_effect_data), p(turnout_effect_model)), by = q]$V1
save(tab("lrrrrrrrr", body, row("Question", "Max $\\widehat{R}$", "Min ESS", "$\\widehat{R}$ turnout", "ESS turnout",
                                "$R^2$ cells", "$R^2$ all", "Effect, data", "Effect, model")), "s_bayes_diag")
gs <- rd("bayes_gibbs_vs_stan.csv")
isp <- grepl("^P\\(", gs$quantity); isshare <- grepl("share|turnout \\(median\\)", gs$quantity, ignore.case = TRUE)
body <- sapply(seq_len(nrow(gs)), function(i) with(gs[i], row(quantity,
  if (isp[i]) pr3(gibbs) else if (isshare[i]) p(gibbs, 2) else f(gibbs, 3),
  if (isp[i]) pr3(stan) else if (isshare[i]) p(stan, 2) else f(stan, 3))))
save(c(tab("lrr", body, row("Quantity (Q1)", "Gibbs", "Stan")),
       sprintf("%% Stan: max R-hat %s, min bulk ESS %s, divergences %s", f(gs$stan_max_rhat[1], 3), n0(round(gs$stan_min_ess_bulk[1])), gs$stan_divergences[1])),
     "s_bayes_stan")
prs <- rd("bayes_prior_sensitivity.csv")
body <- prs[, row(f(s0, 2), p(sd_province_turnout_effect), p(turnout, 2), f(p_quorum, 3), p(yes), p(turnout_dec), p(yes_dec_no)), by = s0]$V1
save(tab("rrrrrrr", body, row("$s_0$", "SD province effect", "Turnout", "P(quorum)", "YES", "Turnout, decl.", "YES, decl.\\ NO")), "s_bayes_prior")

# --- the four versions of the model: why April 2016 turnout is not a predictor --
allc <- rd("bayes_coefficients.csv")[q == 1 & effect == "Extra voters"]
vers <- data.table(model = c("Main model", "Same model without province effects",
                             "April 2016 turnout as the referendum-turnout predictor",
                             "April 2016 turnout as the predictor, without province effects",
                             "Own mayoral turnout adjusted for its election day"),
                   variant = c("main", "noprov", "april2016", "april2016_noprov", "dateadj"),
                   label = c("2011 and Dec.\\ 2016 turnout, province effects (main)", "2011 and Dec.\\ 2016 turnout, no province effects",
                             "April 2016 turnout, province effects", "April 2016 turnout, no province effects",
                             "Main, own mayoral turnout adjusted for its election day"))
uc1 <- rd("h4_universal_concurrency.csv")[q == 1]
body <- sapply(seq_len(nrow(vers)), function(i) {
  m <- allc[model == vers$model[i]]
  own <- m[predictor == "Own last mayoral turnout"]; rt <- m[grepl("^Referendum turnout|^Turnout, April 2016", predictor)]
  sdp <- m[predictor == "SD of province effects"]; u <- uc1[variant == vers$variant[i]]
  row(vers$label[i], f(own$mean, 2), f(rt$mean, 2), sprintf("[%s, %s]", f(rt$lo, 2), f(rt$hi, 2)),
      if (nrow(sdp)) p(sdp$mean) else "--", p(u$turnout), pr(u$p_quorum))
})
save(tab(">{\\raggedright\\arraybackslash}p{4.6cm}rrrrrr", body, row("Version", "Own mayoral", "Referendum", "95\\% int.", "SD province",
                                     "Turnout Q1", "P(quorum)")), "s_bayes_versions")

# --- S16: concurrency in Sicily and Friuli-Venezia Giulia --------------------
ss <- rd("h4_special_statute.csv")
rl <- c("Ordinary-statute regions and Sardinia (rule not used)" = "Ordinary statute and Sardinia (rule not used)",
        FRIULIVENEZIAGIULIA = "Friuli-Venezia Giulia", SICILIA = "Sicily", TRENTINOALTOADIGE = "Trentino-Alto Adige",
        VALLEDAOSTA = "Valle d'Aosta")
body <- ss[, row(rl[group], n0(municipalities), n0(official), n0(flagged),
                 sprintf("%s (%s)", n0(false_positives), n0(electors_false_positives)),
                 sprintf("%s (%s)", n0(false_negatives), n0(electors_false_negatives))), by = group]$V1
save(tab(">{\\raggedright\\arraybackslash}p{5cm}rrrrr", body,
         row("Region", "Mun.", "Official", "Rule", "False + (electors)", "False $-$ (electors)")), "s_special")

# --- numbers quoted in the prose of the SI Appendix (tables/si_numbers.tex) --
# Each becomes a LaTeX macro, so that the text reads the same output files as
# the tables and nothing is typed by hand.
mac <- function(name, value) sprintf("\\newcommand{\\%s}{%s}", name, value)
bd  <- rd("bayes_diagnostics.csv"); dts <- rd("bayes_last_mayoral_dates.csv")
br2 <- rd("ballot_refusal.csv"); me2 <- rd("main_estimates.csv"); ss2 <- rd("h4_special_statute.csv")
de <- function(d) p(dts[date == d, day_effect][1])
rng <- function(x, d = 2) if (diff(range(round(100 * x, d))) == 0) p(x[1], d) else sprintf("%s to %s", p(min(x), d), p(max(x), d))
mw <- me2[id == "2022_pooled" & weighting == "weighted"]
s26 <- rd("sensitivity_march2026_interval.csv")
save(c(
  mac("SIconstrTurnout", rng(bd$constraints_change_turnout)),
  mac("SIconstrDecl", rng(bd$constraints_change_decliners)),
  mac("SIconstrBind", rng(bd$constraints_bind_share_electors, 1)),
  mac("SIconstrBindBig", rng(bd$constraints_bind_share_electors_cities_30k, 1)),
  mac("SIcmpSE", p(median(bd$comparison_mean_se_median), 2)),
  mac("SIcmpSEmax", p(max(bd$comparison_mean_se_max), 1)),
  mac("SIdayEU", de("2019-05-26")), mac("SIdayRef", de("2020-09-20")), mac("SIdaySar", de("2020-10-25")),
  mac("SIdayNinteen", n0(dts[date == "2019-05-26" & grepl("^Did not", group), municipalities])),
  mac("SIdaySeventeen", n0(dts[date == "2017-06-11" & group == "Elected a mayor on 12 June 2022 (model data)", municipalities])),
  mac("SInegTwoTwo", n0(br2[id == "2022", municipalities_negative])), mac("SInegTwoTwoV", n0(-br2[id == "2022", negative_total])),
  mac("SInegTwoZero", n0(br2[id == "2020", municipalities_negative])), mac("SInegTwoZeroV", n0(-br2[id == "2020", negative_total])),
  mac("SIsicMiss", n0(ss2[group == "SICILIA", false_negatives])), mac("SIsicMissE", n0(ss2[group == "SICILIA", electors_false_negatives])),
  mac("SIvdaFP", n0(ss2[group == "VALLEDAOSTA", false_positives])), mac("SIvdaFPE", n0(ss2[group == "VALLEDAOSTA", electors_false_positives])),
  mac("SInUsed", n0(mw$n)), mac("SInSample", n0(mw$n_sample)),
  mac("SInUsedTwenty", n0(me2[id == "2020" & weighting == "weighted", n])),
  mac("SIbootFailed", n0(sum(me2$boot_failed))),
  mac("SIsensMarW", sgn(s26[weighting == "weighted", gap])),
  mac("SIsensMarWci", iv(s26[weighting == "weighted", gap_lo], s26[weighting == "weighted", gap_hi])),
  mac("SIsensMarU", sgn(s26[weighting == "unweighted", gap])),
  mac("SIsensMarUci", iv(s26[weighting == "unweighted", gap_lo], s26[weighting == "unweighted", gap_hi])),
  mac("SIpullLow", sgn(mv[area == "All", cut_low])), mac("SIpullHigh", sgn(mv[area == "All", cut_high])),
  mac("SIpullN", n0(mv[area == "All", municipalities]))), "si_numbers")

cat("Tables written to", normalizePath(out), ":", length(list.files(out)), "files\n")
