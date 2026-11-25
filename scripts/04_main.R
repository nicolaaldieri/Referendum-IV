# =====================================================================
#  04_main.R -- the main results of the paper
#
#  Run from scripts/ after 02_build_panel.R:   Rscript 04_main.R   (about 3 minutes)
#
#  WHAT THIS SCRIPT DOES, IN PLAIN WORDS
#  A mayoral election on referendum day brings people to the polling station.
#  We use it to answer the paper's question: who abstains under a quorum, the
#  indifferent or the opposed? Four results come out of this script.
#
#   1. HOW COMPLIERS VOTE (Table 1). Compliers are the people who vote in the
#      referendum only because they are already at the polling station. We
#      estimate how many they are and how they vote, and compare them with the
#      regular voters, who vote anyway. Done for June 2022 (quorum) and
#      September 2020 (no quorum), counting every municipality the same
#      ("unweighted") and every elector the same ("weighted").
#   2. QUORUM AGAINST NO QUORUM. Is the complier/regular-voter gap different in
#      2022 and in 2020?
#   3. BALLOT REFUSAL. How far referendum voters fell short of local-election
#      voters (a net shortfall, read as people who came for the local election
#      and did not take the referendum ballot), in each referendum that shared
#      its day with a local election (2009, 2020, 2022, 2025).
#   4. WHO IS WHO among the electors of concurrent municipalities: regular
#      voters, compliers, decliners, and those who did not come at all.
#
#  The estimation tools and their symbols (pi, thetaC, thetaA, gap) are
#  explained in helpers/estimation.R.
#
#  INPUT : data/processed/panel.csv.gz
#  OUTPUT: output/tables/main_estimates.csv      result 1, one row per question and weighting
#          output/tables/ols_vs_iv.csv           result 1 without the instrument (OLS)
#          output/tables/quorum_contrast.csv     result 2
#          output/tables/ballot_refusal.csv      result 3
#          output/tables/shortfall_by_question_2022.csv  result 3, June 2022 question by question
#          output/tables/decomposition.csv       result 4
#          output/figures/fig2_ballot_refusal.(pdf|png)   Figure 2 of the paper
#          output/figures/figS_complier_shares.(pdf|png)  compliers and regular voters, by question
# =====================================================================

source("helpers/estimation.R")    # make_fd(), est(), fast_rho(), ...
source("helpers/plot_style.R")    # colours, theme, save_fig()
set.seed(20261104)                # the bootstrap draws random samples: fixing the seed makes
                                  # every run give the same numbers
R_BOOT <- 999                     # number of bootstrap samples

root <- normalizePath("..")
tabs <- file.path(root, "output", "tables"); dir.create(tabs, recursive = TRUE, showWarnings = FALSE)
S <- load_main_sample(root); pan <- S$pan; B <- S$B; attr <- S$attr
cat("Main sample:", uniqueN(B$key), "municipalities\n")

# =====================================================================
# 1. How compliers vote, and how regular voters vote
# =====================================================================
# Each referendum is compared with an earlier one of the same kind in which no
# municipality had a local election:
#   June 2022 (abrogative, quorum)            against April 2016
#   September 2020 (constitutional, no quorum) against December 2016
# "2022 pooled" averages the five questions of June 2022 within each
# municipality, so that each municipality counts once. It is our primary
# summary (chosen when the preliminary analysis was planned, which already
# reported it; it is not a pre-registration). Every question is reported too.
# Effects are per elector of the target referendum; "weighted" counts every
# elector of the target referendum the same (helpers/estimation.R, att_w()).
# Q3 asked to end magistrates' switches between judging and prosecuting
# functions ("separazione delle funzioni dei magistrati", DPR 6 April 2022).
q22 <- c("Q1 Severino law", "Q2 Pre-trial detention", "Q3 Separation of functions",
         "Q4 Judicial councils", "Q5 CSM candidacies")
fd <- c(setNames(lapply(1:5, function(k) make_fd(B, attr, "2022", k)), paste0("2022_", 1:5)),
        list("2022_pooled" = make_fd(B, attr, "2022", 1:5),
             "2020" = make_fd(B, attr, "2020", 1, base = "2016D")))
labels <- c(setNames(paste("June 2022,", q22), paste0("2022_", 1:5)),
            "2022_pooled" = "June 2022, five questions pooled",
            "2020" = "September 2020, seat cut (no quorum)")
main <- rbindlist(lapply(names(fd), function(id) {
  cat("  estimating", id, "\n")
  rbind(data.table(id = id, weighting = "unweighted", est(fd[[id]], label = labels[id], R = R_BOOT)),
        data.table(id = id, weighting = "weighted",   est(fd[[id]], w = "electors", label = labels[id], R = R_BOOT)))
}))
fwrite(main, file.path(tabs, "main_estimates.csv"))

pp <- function(x, d = 1) formatC(100 * x, format = "f", digits = d)     # 0.389 -> "38.9"
cat("\nTable 1. Compliers and regular voters (percentage points; standard errors in brackets)\n")
print(main[, .(id, weighting, concurrent = n_treated,
               `turnout effect` = sprintf("%s (%s)", pp(pi), pp(pi_se)),
               `complier YES` = sprintf("%s (%s)", pp(thetaC), pp(thetaC_se)),
               `regular YES` = sprintf("%s (%s)", pp(thetaA), pp(thetaA_se)),
               gap = sprintf("%s (%s)", pp(gap), pp(gap_se)),
               `gap 95% interval` = sprintf("[%s, %s]", pp(gap_lo), pp(gap_hi)),
               `blank/invalid among compliers` = pp(bi_share))])

# Figure for the supplement: compliers against regular voters, question by question
short_lab <- c(setNames(paste("2022,", q22), paste0("2022_", 1:5)),
               "2022_pooled" = "2022, five questions pooled", "2020" = "2020, seat cut (no quorum)")
fp <- main[, .(id, weighting, lab = factor(short_lab[id], levels = rev(short_lab)),
               thetaC, thetaC_lo, thetaC_hi, thetaA, thetaA_lo, thetaA_hi)]
fpl <- rbind(fp[, .(lab, weighting, who = "Compliers", est = thetaC, lo = thetaC_lo, hi = thetaC_hi)],
             fp[, .(lab, weighting, who = "Regular voters", est = thetaA, lo = thetaA_lo, hi = thetaA_hi)])
fpl[, panel := factor(weighting, levels = c("weighted", "unweighted"),
                      labels = c("Every elector counts the same", "Every municipality counts the same"))]
dodge <- position_dodge(width = 0.55)
pc <- ggplot(fpl, aes(100 * est, lab, colour = who, shape = who, group = who)) +
  geom_vline(xintercept = 50, colour = rule_zero, linewidth = 0.3) +
  geom_linerange(aes(xmin = 100 * lo, xmax = 100 * hi), position = dodge, linewidth = 0.5) +
  geom_point(position = dodge, size = 2.1) +
  scale_colour_manual(values = c(col_orange, col_blue)) + scale_shape_manual(values = c(17, 16)) +
  facet_wrap(~panel) + labs(x = "YES share of valid votes (%)", y = NULL) +
  theme(panel.grid.major.x = element_line(colour = rule_grid, linewidth = 0.3),
        panel.grid.major.y = element_blank())
save_fig(pc, "figS_complier_shares", height = 3.4)

# ---------------------------------------------------------------------
# 1b. The same regression without the instrument (OLS), for comparison
# ---------------------------------------------------------------------
# thetaC is the slope of the change in YES votes on the change in valid votes,
# using only the part of the change in valid votes due to the mayoral election
# (two-stage least squares). Ordinary least squares (OLS) uses ALL changes in
# valid votes, whatever caused them. If turnout moves for reasons that also
# move preferences (for example, where the promoters mobilised their own
# supporters), OLS mixes the two. Three versions:
#   ols_same     the same regression, sample and weights as the 2SLS estimate,
#                with the change in valid votes not instrumented
#   ols_other    the same regression among municipalities WITHOUT a mayoral
#                election: changes in turnout that have other causes
#   ols_levels   the simplest comparison: across municipalities in the target
#                referendum, YES votes per elector on valid votes per elector,
#                within province (no change over time, no instrument)
# Standard errors are robust (one row per municipality).
ols <- rbindlist(lapply(c("2022_pooled", paste0("2022_", 1:5), "2020"), function(this) {
  d <- copy(fd[[this]])
  rbindlist(lapply(c("unweighted", "weighted"), function(wt) {
    # base weights, then the weights of the 2SLS estimate (set with $, not inside
    # d[...], so that the second pass cannot pick up the first pass's column)
    d$bw <- if (wt == "weighted") d$electors else rep(1, nrow(d))
    d$aw <- att_w(d$conc, d$prov, d$bw)
    m_same  <- feols(dY ~ dV | prov, d[aw > 0], weights = ~aw, vcov = "hetero")
    m_other <- feols(dY ~ dV | prov, d[conc == 0], weights = ~bw, vcov = "hetero")
    m_lev   <- feols(yes_pe ~ valid_pe | prov, d, weights = ~bw, vcov = "hetero")
    m <- main[main$id == this & main$weighting == wt]
    data.table(id = this, weighting = wt, label = labels[this],
               iv = m$thetaC, iv_se = m$thetaC_se,
               ols_same = coef(m_same)[["dV"]], ols_same_se = se(m_same)[["dV"]],
               ols_other = coef(m_other)[["dV"]], ols_other_se = se(m_other)[["dV"]], n_other = nobs(m_other),
               ols_levels = coef(m_lev)[["valid_pe"]], ols_levels_se = se(m_lev)[["valid_pe"]])
  }))
}))
fwrite(ols, file.path(tabs, "ols_vs_iv.csv"))
cat("\nYES votes per extra valid vote: 2SLS against OLS (%)\n")
print(ols[, .(id, weighting, `2SLS` = pp(iv), `OLS same` = pp(ols_same), `OLS no mayoral election` = pp(ols_other),
              `OLS levels` = pp(ols_levels))])

# =====================================================================
# 2. Quorum against no quorum: is the gap different in 2022 and 2020?
# =====================================================================
# The gap is estimated in the same municipalities for the two referendums, so
# the two estimates are not independent. We therefore resample municipalities
# once and recompute BOTH gaps and their difference on each sample.
dd <- merge(fd[["2022_pooled"]][, .(key, prov, c22 = conc, dY22 = dY, dN22 = dN, y22 = yes_pe, v22 = valid_pe, w22 = electors)],
            fd[["2020"]][, .(key, c20 = conc, dY20 = dY, dN20 = dN, y20 = yes_pe, v20 = valid_pe, w20 = electors)],
            by = "key")
gap_one <- function(x, dY, dN, z, y, v, w = NULL) {      # the gap for one referendum,
  aw <- att_w(x[[z]], x$prov, if (is.null(w)) NULL else x[[w]])   # as in derived()
  k <- aw > 0; x <- x[k]; aw <- aw[k]
  rY <- fast_rho(x[[dY]], x[[z]], x$prov, aw); rN <- fast_rho(x[[dN]], x[[z]], x$prov, aw)
  tr <- x[[z]] == 1; wt <- aw[tr]
  Y1 <- sum(wt * x[[y]][tr]) / sum(wt); V1 <- sum(wt * x[[v]][tr]) / sum(wt)
  rY / (rY + rN) - (Y1 - rY) / (V1 - rY - rN)
}
contrast <- function(x, wgt) {
  g22 <- gap_one(x, "dY22", "dN22", "c22", "y22", "v22", if (wgt) "w22")
  g20 <- gap_one(x, "dY20", "dN20", "c20", "y20", "v20", if (wgt) "w20")
  c(gap_2022 = g22, gap_2020 = g20, difference = g22 - g20)
}
qc <- rbindlist(lapply(c(FALSE, TRUE), function(wgt) {
  point <- contrast(dd, wgt)
  boot  <- t(replicate(R_BOOT, contrast(dd[sample(.N, .N, replace = TRUE)], wgt)))
  data.table(weighting = if (wgt) "weighted" else "unweighted", stat = names(point), est = point,
             se = apply(boot, 2, sd), lo = apply(boot, 2, quantile, 0.025), hi = apply(boot, 2, quantile, 0.975))
}))
fwrite(qc, file.path(tabs, "quorum_contrast.csv"))
cat("\nQuorum against no quorum: gap between compliers and regular voters (percentage points)\n")
print(qc[, .(weighting, stat, est = pp(est), se = pp(se), interval = sprintf("[%s, %s]", pp(lo), pp(hi)))])

# =====================================================================
# 3. Ballot refusal: the shortfall of referendum voters among local-election voters
# =====================================================================
# In a municipality with a local election on referendum day we know two
# official totals: how many people voted in the local election (L) and how
# many voted in the referendum (V). There is no record of who refused a
# ballot, so L - V is a NET shortfall:
#     L - V = (voted for mayor only) - (voted in the referendum only).
# It equals the number of mayoral voters who refused the referendum ballot
# only if nobody voted in the referendum alone; otherwise it is a LOWER
# bound on them. Two things push the other way: the electorates differ
# (citizens of other EU countries can vote for mayor but not in the
# referendum; Italians registered abroad vote in the referendum by post, so
# if they come back to vote for mayor they cannot take a referendum ballot
# here). We call L - V "ballot refusal" or "decliners" for short, and report
# how often it is negative: a negative value can only come from
# referendum-only voting or from the electorate mismatch.
#   Sample: all ordinary-statute municipalities with a concurrent local election.
#   Referendum voters: averaged over the questions (a voter may take some
#   ballots and decline others, so the count differs slightly by question).
ro <- pan[ordinary == 1 & concurrent == 1 & !is.na(local_voters),
          .(local = local_voters[1], local_mun = local_voters_mun[1], local_prov = local_voters_prov[1],
            voters = mean(voters), electors = mean(electors)), by = .(ref_id, key)]
episode <- function(x, lv, id, when, local_election, quorum) {
  x <- x[!is.na(get(lv))]
  L <- x[[lv]]; V <- x$voters
  # 95% interval from resampling municipalities: how much the share depends on which
  # municipalities happen to be in the group
  bt <- replicate(R_BOOT, { s <- sample.int(length(L), replace = TRUE); (sum(L[s]) - sum(V[s])) / sum(L[s]) })
  data.table(id = id, referendum = when, quorum = quorum, local_election = local_election,
             municipalities = length(L), local_voters = sum(L), referendum_voters = round(sum(V)),
             declined = round(sum(L) - sum(V)), declined_share = (sum(L) - sum(V)) / sum(L),
             lo = unname(quantile(bt, 0.025)), hi = unname(quantile(bt, 0.975)),
             declined_per_elector = (sum(L) - sum(V)) / sum(x$electors),
             median_municipality = median((L - V) / L),
             p10_municipality = unname(quantile((L - V) / L, 0.1)),
             p90_municipality = unname(quantile((L - V) / L, 0.9)),
             share_municipalities_above_5pct = mean((L - V) / L > 0.05),
             # where more people voted in the referendum than for mayor
             municipalities_negative = sum(L < V), negative_total = round(sum((L - V)[L < V])))
}
# The two 2009 rows by type of runoff overlap: a municipality with both a
# municipal and a provincial runoff appears in each.
br <- rbind(
  episode(ro[ref_id == "2009"], "local",      "2009",      "June 2009",      "Municipal or provincial runoff", TRUE),
  episode(ro[ref_id == "2009"], "local_mun",  "2009_mun",  "June 2009",      "Municipal runoff",               TRUE),
  episode(ro[ref_id == "2009"], "local_prov", "2009_prov", "June 2009",      "Provincial runoff",              TRUE),
  episode(ro[ref_id == "2020"], "local",      "2020",      "September 2020", "Municipal first round",          FALSE),
  episode(ro[ref_id == "2022"], "local",      "2022",      "June 2022",      "Municipal first round",          TRUE),
  episode(ro[ref_id == "2025"], "local",      "2025",      "June 2025",      "Municipal runoff",               TRUE))
# the share question by question (lowest and highest), to show how little it depends on
# averaging over questions
byq_all <- pan[ordinary == 1 & concurrent == 1 & !is.na(local_voters),
               .(local_voters = sum(local_voters), referendum_voters = sum(voters),
                 s = (sum(local_voters) - sum(voters)) / sum(local_voters)), by = .(id = ref_id, q)]
# question by question in June 2022: if mayoral voters had singled out one
# question (for example question 1, on a law about mayors), its shortfall
# would differ from the others
fwrite(byq_all[id == "2022", .(q, local_voters, referendum_voters, shortfall = s)],
       file.path(tabs, "shortfall_by_question_2022.csv"))
byq <- byq_all[, .(lowest_question = min(s), highest_question = max(s)), by = id]
br <- merge(br, byq, by = "id", all.x = TRUE, sort = FALSE)
fwrite(br, file.path(tabs, "ballot_refusal.csv"))
cat("\nBallot refusal: local-election voters minus referendum voters (net shortfall)\n")
print(br[, .(referendum, quorum, local_election, municipalities, local_voters, declined,
             `declined %` = pp(declined_share), interval = sprintf("[%s, %s]", pp(lo), pp(hi)),
             `median municipality %` = pp(median_municipality))])

# =====================================================================
# 4. Who is who among the electors of concurrent municipalities
# =====================================================================
# Every elector of a concurrent municipality falls in one of four groups:
#   regular voters   would have voted in the referendum anyway
#   compliers        voted in the referendum only because of the mayoral election
#   decliners        came for the mayor, did not take the referendum ballot (net shortfall)
#   did not come     did not go to the polling station at all
# Decliners and "did not come" come from official totals (decliners as the
# net shortfall of result 3, so the four groups add up only under its
# reading). The split of referendum voters into regular voters and compliers
# uses the estimated effect on turnout (pi, elector-weighted, from result 1),
# which refers to the same electors of concurrent municipalities. Main sample
# only, so that the four shares refer to the same municipalities.
decomp <- rbindlist(lapply(c("2022", "2020"), function(r) {
  x <- merge(fd[[if (r == "2022") "2022_pooled" else "2020"]][conc == 1, .(key, voters, electors)],
             ro[ref_id == r, .(key, local)], by = "key")
  pi_w <- main[id == (if (r == "2022") "2022_pooled" else "2020") & weighting == "weighted"]$pi
  E <- sum(x$electors); turnout <- sum(x$voters) / E
  data.table(referendum = if (r == "2022") "June 2022 (quorum)" else "September 2020 (no quorum)",
             municipalities = nrow(x),
             group = c("Regular voters", "Compliers", "Decliners", "Did not come"),
             share = c(turnout - pi_w, pi_w, (sum(x$local) - sum(x$voters)) / E, 1 - sum(x$local) / E))
}))
fwrite(decomp, file.path(tabs, "decomposition.csv"))
cat("\nElectors of concurrent municipalities, by group (%)\n")
print(dcast(decomp, group ~ referendum, value.var = "share", fun.aggregate = function(z) round(100 * z, 1)))

# =====================================================================
# Figure 2: ballot refusal, and who is who
# =====================================================================
# Panel A: the net shortfall (local-election voters minus referendum voters)
#          as a share of local-election voters, in the four referendums. Thin bars; the value is printed above each bar; the thin
#          line is the 95% interval from resampling municipalities.
# Panel B: the four groups as parts of the whole electorate, 2022 against 2020.
# Decliners are green in both panels.
a <- br[id %in% c("2009", "2020", "2022", "2025")]
a <- a[order(match(id, c("2009", "2020", "2022", "2025")))]                 # in time order
short <- c("2009" = "Jun 2009", "2020" = "Sep 2020", "2022" = "Jun 2022", "2025" = "Jun 2025")
xl <- sprintf("%s\n%s\nn = %s", short[a$id], ifelse(a$quorum, "quorum", "no quorum"),
              trimws(format(a$municipalities, big.mark = ",")))             # n = municipalities
a[, x := factor(xl, levels = xl)]
pA <- ggplot(a, aes(x, 100 * declined_share)) +
  geom_col(fill = col_green, width = 0.45) +
  geom_linerange(aes(ymin = 100 * lo, ymax = 100 * hi), colour = ink, linewidth = 0.4) +
  geom_text(aes(y = 100 * hi, label = sprintf("%.1f%%", 100 * declined_share)), vjust = -0.6, colour = ink, size = 2.9) +
  scale_y_continuous(limits = c(0, 24), expand = expansion(mult = c(0, 0.02))) +
  labs(x = NULL, y = "Local-election voters minus referendum\nvoters (% of local-election voters)",
       title = "A. Net shortfall in four referendums")
b <- copy(decomp)
b[, group := factor(group, levels = rev(c("Regular voters", "Compliers", "Decliners", "Did not come")))]
b[, referendum := factor(referendum, levels = c("September 2020 (no quorum)", "June 2022 (quorum)"))]
setorder(b, referendum, -group)
b[, mid := cumsum(share) - share / 2, by = referendum]              # where to print each value
pB <- ggplot(b, aes(100 * share, referendum, fill = group)) +
  geom_col(width = 0.5, colour = "white", linewidth = 0.7) +       # white gaps separate the segments
  geom_text(data = b[share > 0.05], aes(x = 100 * mid, label = sprintf("%.0f%%", 100 * share)),
            colour = ink, size = 2.9) +
  scale_fill_manual(values = c("Regular voters" = col_blue, "Compliers" = col_orange,
                               "Decliners" = col_green, "Did not come" = col_grey),
                    breaks = c("Regular voters", "Compliers", "Decliners", "Did not come")) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.01))) +
  labs(x = "Share of electors (%)", y = NULL,
       title = "B. Electors where a mayor was elected that day") +
  theme(panel.grid.major.y = element_blank())
save_fig(pA + pB + plot_layout(widths = c(1, 1.25), guides = "collect") & theme(legend.position = "bottom"),
         "fig2_ballot_refusal", height = 3.3)
cat("\nDone: tables in output/tables/, figures in output/figures/\n")
