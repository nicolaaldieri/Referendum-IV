# =====================================================================
#  03_descriptives.R -- describe the data and test the comparison
#
#  Run from scripts/ after 02_build_panel.R:   Rscript 03_descriptives.R
#
#  WHAT THIS SCRIPT DOES, IN PLAIN WORDS
#  Before estimating anything, we look at the data and ask whether the
#  comparison we rely on is fair. Our comparison is between municipalities that
#  voted for mayor on referendum day ("concurrent") and the others. It is fair
#  only if the two groups would have behaved alike without the mayoral election.
#  We cannot see that directly, but we can check three things:
#
#   1. The referendums at a glance: dates, turnout, how many municipalities
#      were concurrent.
#   2. BALANCE: before the referendum, did the two groups look alike (size,
#      past turnout, past votes, income, education...)?
#   3. EVENT STUDY: in the referendums BEFORE the concurrent one, did the two
#      groups move together ("pretests")? And in the referendums AFTER it, once
#      the mayoral election is gone, do they move together again ("removed
#      treatment")? If yes, the jump we see on the concurrent day is due to the
#      mayoral election and not to something else about those municipalities.
#
#  INPUT : data/processed/panel.csv.gz
#  OUTPUT: output/tables/referendums_overview.csv   one line per referendum
#          output/tables/balance_2022.csv, balance_2020.csv
#          output/tables/event_study.csv            every coefficient
#          output/tables/event_study_pretests.csv   joint tests of the pretests
#          output/tables/raw_means_by_group.csv
#          output/tables/fig1_lines.csv                    the numbers drawn in Figure 1
#          output/figures/fig1_comparison.(pdf|png)        Figure 1 of the paper
#          output/figures/figS_event_study_2022.(pdf|png)  event study, 2022 group
#          output/figures/figS_event_study_2020.(pdf|png)  same for the 2020 group
#          output/figures/figS_raw_means.(pdf|png)         raw averages by group
#          output/figures/figS_characteristics.(pdf|png)   who the concurrent municipalities are
# =====================================================================

source("helpers/estimation.R")    # load_main_sample(), get_out()
source("helpers/plot_style.R")    # colours, theme, save_fig()

root <- normalizePath("..")
tabs <- file.path(root, "output", "tables"); dir.create(tabs, recursive = TRUE, showWarnings = FALSE)
S <- load_main_sample(root); pan <- S$pan; B <- S$B; attr <- S$attr
cat("Main sample:", uniqueN(B$key), "municipalities\n")

# =====================================================================
# 1. The referendums at a glance
# =====================================================================
# National figures use all municipalities in Italy (votes cast abroad are not in
# the municipal files). Turnout is taken from the first question; the YES share
# pools all questions of a referendum.
desc <- pan[, .(date = date[1], kind = kind[1], quorum = quorum[1], questions = uniqueN(q),
                electors_italy = sum(electors[q == min(q)]), voters_italy = sum(voters[q == min(q)]),
                yes = sum(yes), no = sum(no),
                concurrent_ordinary = uniqueN(key[concurrent == 1 & ordinary == 1])), by = ref_id]
desc[, `:=`(turnout_italy = voters_italy / electors_italy, yes_share_italy = yes / (yes + no))]
desc <- merge(desc, B[, .(municipalities_main = uniqueN(key),
                          concurrent_main = uniqueN(key[concurrent == 1])), by = ref_id],
              by = "ref_id", all.x = TRUE)
setorder(desc, date)
fwrite(desc[, .(ref_id, date, kind, quorum, questions, electors_italy, turnout_italy, yes_share_italy,
                concurrent_ordinary, municipalities_main, concurrent_main)],
       file.path(tabs, "referendums_overview.csv"))
print(desc[, .(ref_id, date, kind, quorum, questions, turnout = round(100 * turnout_italy, 1),
               yes = round(100 * yes_share_italy, 1), concurrent_ordinary, concurrent_main)])

# =====================================================================
# 2. Balance: do concurrent and other municipalities look alike beforehand?
# =====================================================================
# For each characteristic we report
#   mean_t, mean_c   the averages in concurrent and other municipalities
#   std_diff         their difference in standard deviations (a common rule of
#                    thumb: below 0.1 is small, above 0.25 is large)
#   within           the difference between municipalities of the SAME province,
#                    which is the comparison our estimates use, with its
#                    standard error
# Turnout and YES share in earlier referendums are the most telling rows: they
# are the outcome itself, measured before the mayoral election existed.
pre <- Reduce(function(a, b) merge(a, b, by = "key", all.x = TRUE), list(
  get_out(B, "2016A")[, .(key, t16a = turnout, y16a = yes / (yes + no))],
  get_out(B, "2016D")[, .(key, t16d = turnout, y16d = yes / (yes + no))],
  get_out(B, "2011")[,  .(key, t11 = turnout,  y11 = yes / (yes + no))],
  attr))
pre[, `:=`(loge = log(e16), north = as.integer(macro == "North"), south = as.integer(macro == "South"),
           linc21 = log(income2021), linc19 = log(income2019), ldens = log(density))]
common <- c(loge = "Log electors, April 2016",
            t11 = "Turnout, June 2011", y11 = "YES share, June 2011",
            t16a = "Turnout, April 2016", y16a = "YES share, April 2016",
            t16d = "Turnout, December 2016", y16d = "YES share, December 2016",
            sh18_m5s = "Five Star Movement, 2018", sh18_lega = "League, 2018",
            sh18_pd = "Democratic Party, 2018", sh18_fi = "Forza Italia, 2018",
            sh18_fdi = "Brothers of Italy, 2018", turnout19 = "Turnout, European elections 2019")
vars22 <- c(common, sh65_2022 = "Share aged 65 and over, 2022", sh1834_2022 = "Share of adults aged 18-34, 2022",
            linc21 = "Log taxable income per taxpayer, 2021", sh_tertiary = "Share with tertiary education, 2021",
            ldens = "Log residents per km2", altitude = "Altitude (metres)", north = "North", south = "South")
# for 2020 we use characteristics measured before September 2020 where we have them
vars20 <- c(common, sh65_2020 = "Share aged 65 and over, 2020", sh1834_2020 = "Share of adults aged 18-34, 2020",
            linc19 = "Log taxable income per taxpayer, 2019", sh_tertiary = "Share with tertiary education, 2021",
            ldens = "Log residents per km2", altitude = "Altitude (metres)", north = "North", south = "South")
balance <- function(dd, z, vars) rbindlist(lapply(names(vars), function(v) {
  x <- dd[!is.na(get(v))]
  m1 <- x[get(z) == 1, mean(get(v))]; m0 <- x[get(z) == 0, mean(get(v))]
  sdp <- sqrt((x[get(z) == 1, var(get(v))] + x[get(z) == 0, var(get(v))]) / 2)
  # North and South do not vary within a province, so no province fixed effects there.
  # Within province, the other municipalities are weighted as in the estimates
  # (helpers/estimation.R, att_w()), so the difference describes concurrent ones.
  x[, aw := att_w(get(z), prov)]
  fe <- if (v %in% c("north", "south")) feols(as.formula(paste(v, "~", z)), x, vcov = "hetero") else
    feols(as.formula(paste(v, "~", z, "| prov")), x[aw > 0], weights = ~aw, vcov = "hetero")
  data.table(var = v, label = vars[v], mean_t = m1, mean_c = m0, std_diff = (m1 - m0) / sdp,
             within = coef(fe)[z], within_se = se(fe)[z], sd_pooled = sdp)
}))
bal22 <- balance(pre, "conc22", vars22); bal20 <- balance(pre, "conc20", vars20)
fwrite(bal22, file.path(tabs, "balance_2022.csv")); fwrite(bal20, file.path(tabs, "balance_2020.csv"))
cat("\nBalance, 2022 concurrency (past outcomes):\n")
print(bal22[var %in% c("t11", "y11", "t16a", "y16a", "t16d", "y16d"),
            .(label, mean_t = round(mean_t, 3), mean_c = round(mean_c, 3), std_diff = round(std_diff, 2),
              within = round(within, 4), within_se = round(within_se, 4))])

# ---- Figure for the supplement: who are the concurrent municipalities? ----
# Each characteristic as a difference between concurrent and other
# municipalities, in standard deviations (so that size, income and votes can be
# read on one scale): across Italy (raw), and between municipalities of the
# same province (the comparison the estimates use). The design does not need
# the two groups to be alike in levels, only to change alike; this figure
# shows who they are, and how much of the difference the province comparison
# already removes. The pale band marks differences below 0.1 standard
# deviations, a common threshold for "small".
cf <- bal22[!var %in% c("north", "south")]
cf <- rbind(cf[, .(label, where = "Across Italy", d = std_diff)],
            cf[, .(label, where = "Within the same province", d = within / sd_pooled)])
cf[, label := factor(label, levels = rev(bal22[!var %in% c("north", "south")]$label))]
pcf <- ggplot(cf, aes(d, label, colour = where, shape = where)) +
  annotate("rect", xmin = -0.1, xmax = 0.1, ymin = -Inf, ymax = Inf, fill = "#f1f1ef") +
  geom_vline(xintercept = 0, colour = rule_zero, linewidth = 0.3) +
  geom_point(size = 2.1) +
  scale_colour_manual(values = c("Across Italy" = rule_zero, "Within the same province" = col_blue)) +
  scale_shape_manual(values = c("Across Italy" = 15, "Within the same province" = 16)) +
  scale_x_continuous(breaks = seq(-1, 0.5, 0.25)) +
  labs(x = "Concurrent minus other municipalities (standard deviations)", y = NULL) +
  theme(panel.grid.major.x = element_line(colour = rule_grid, linewidth = 0.3),
        panel.grid.major.y = element_blank())
save_fig(pcf, "figS_characteristics", width = 6.5, height = 4.2)

# =====================================================================
# 3. Raw averages by group, referendum by referendum
# =====================================================================
# One row per municipality and referendum (questions averaged or pooled).
mr <- B[ref_id %in% ref_levels, .(turnout = mean(turnout), yes_share = sum(yes) / sum(yes + no),
                                  yes_pe = mean(yes_pe), conc = max(concurrent)),
        by = .(key, ref_id)]
mr <- merge(mr, attr[, .(key, prov, conc22, conc20, e16)], by = "key")
mr[, group := fifelse(conc22 == 1, "Mayoral election on 12 June 2022",
                      fifelse(conc20 == 1, "Mayoral election on 20 September 2020", "Other municipalities"))]
# (a handful of tiny municipalities have no valid vote in some referendum: skipped in the average)
raw <- mr[, .(turnout = mean(turnout), yes_share = mean(yes_share, na.rm = TRUE), n = .N), by = .(ref_id, group)]
fwrite(raw, file.path(tabs, "raw_means_by_group.csv"))

two_line <- sub(" ", "\n", ref_short)        # "Jun\n2022": the axis labels fit on two lines
raw[, ref := factor(ref_id, levels = ref_levels, labels = two_line[ref_levels])]
raw[, group := factor(group, levels = c("Mayoral election on 12 June 2022",
                                        "Mayoral election on 20 September 2020", "Other municipalities"))]
gcol <- c(col_blue, col_orange, rule_zero); gshape <- c(16, 17, 15)
raw_panel <- function(v, title, ylab) ggplot(raw, aes(ref, 100 * get(v), colour = group, shape = group, group = group)) +
  geom_line(linewidth = 0.5) + geom_point(size = 2.1) +
  scale_colour_manual(values = gcol) + scale_shape_manual(values = gshape) +
  labs(x = NULL, y = ylab, title = title)
save_fig(raw_panel("turnout", "A. Referendum turnout", "Turnout (%)") +
           raw_panel("yes_share", "B. YES share of valid votes", "YES share (%)") +
           plot_layout(guides = "collect") & theme(legend.position = "bottom"),
         "figS_raw_means", height = 3.3)

# ---- Figure 1: the comparison at a glance ----
# Two lines per panel, over the seven referendums: the municipalities that
# elected their mayor on 12 June 2022, and the other municipalities of the
# same provinces, reweighted as in the estimates (in each province they count
# as much as its concurrent municipalities, in electors of April 2016). In
# each referendum, municipalities holding their own local election that day
# (for example the 2020 group in September 2020) are left out of the
# comparison line. If the design works, the two lines run together except in
# June 2022. This is what the paper's estimates formalise.
fr <- B[ref_id %in% ref_levels, .(electors = mean(electors), voters = mean(voters), yes = sum(yes), no = sum(no),
                                  conc = max(concurrent)), by = .(key, ref_id)]
fr <- merge(fr, attr[, .(key, prov, conc22, e16)], by = "key")
fig1 <- rbindlist(lapply(ref_levels, function(r) {
  x <- fr[ref_id == r & (conc22 == 1 | conc == 0)]
  x[, aw := att_w(conc22, prov, e16)]
  x <- x[aw > 0]
  x[, .(turnout = sum(aw * voters / electors) / sum(aw),
        yes_share = sum(aw * yes / electors) / sum(aw * (yes + no) / electors),
        municipalities = .N), by = .(conc22)][, ref_id := r]
}))
fig1[, group := factor(conc22, levels = c(1, 0),
                       labels = c(sprintf("Elected a mayor on 12 June 2022 (%s municipalities)", fig1[conc22 == 1 & ref_id == "2022"]$municipalities),
                                  "Other municipalities of the same provinces"))]
fig1[, ref := factor(ref_id, levels = ref_levels, labels = two_line[ref_levels])]
fwrite(fig1[, .(ref_id, group, turnout, yes_share, municipalities)], file.path(tabs, "fig1_lines.csv"))
t22 <- match("2022", ref_levels)
f1_panel <- function(v, title, ylim) {
  lab <- fig1[ref_id == "2022"]
  ggplot(fig1, aes(ref, 100 * get(v), colour = group, shape = group, group = group)) +
    annotate("rect", xmin = t22 - 0.45, xmax = t22 + 0.45, ymin = -Inf, ymax = Inf, fill = "#f1f1ef") +
    geom_line(linewidth = 0.6) + geom_point(size = 2.2) +
    geom_text(data = lab, aes(label = sprintf("%.0f%%", 100 * get(v))), colour = ink, size = 2.8,
              nudge_x = 0.42, hjust = 0, show.legend = FALSE) +
    scale_colour_manual(values = c(col_orange, col_blue)) + scale_shape_manual(values = c(17, 16)) +
    scale_y_continuous(limits = ylim) +
    labs(x = NULL, y = NULL, title = title)
}
save_fig(f1_panel("turnout", "A. Referendum turnout (%)", c(0, 80)) +
           f1_panel("yes_share", "B. YES share of valid votes (%)", c(30, 100)) +
           plot_layout(guides = "collect") & theme(legend.position = "bottom", legend.direction = "vertical"),
         "fig1_comparison", height = 3.2)
cat("\nFigure 1 lines (June 2022):\n"); print(fig1[ref_id == "2022"])

# =====================================================================
# 4. Event study: pretests and removed treatment
# =====================================================================
# For the municipalities concurrent in a given referendum (the "group"), we
# estimate how much they differ from the others of the same province in EACH
# referendum, relative to a baseline referendum where the difference is set to
# zero. The regression has
#   - municipality fixed effects (what is permanent about a municipality), and
#   - province-by-referendum fixed effects (whatever moved a whole province in
#     a given referendum),
# and controls for other municipalities being concurrent in other years.
# A good result: about zero everywhere except in the group's own referendum.
#   grp     "conc22" (voted for mayor on 12 June 2022) or "conc20"
#   treat   the group's own referendum
#   base    the baseline referendum
#   wgt     FALSE: every municipality counts the same; TRUE: weighted by the
#           electors of April 2016 (fixed weights, so only behaviour moves)
# As in the main estimates, the other municipalities of each province are
# reweighted to weigh as much as its concurrent ones (att_w() in
# helpers/estimation.R), so the pretests test the same comparison.
event_study <- function(grp, treat, base, wgt) {
  d <- copy(mr)
  d[, g := d[[grp]]]
  wm <- unique(d[, .(key, prov, g, e16)])
  wm[, aw := att_w(g, prov, if (wgt) e16 else NULL)]
  d <- merge(d, wm[, .(key, aw)], by = "key")[aw > 0]
  d[, other_conc := as.integer(conc == 1 & ref_id != treat)]
  d[, ref_id := factor(ref_id, levels = ref_levels)]
  pre_refs <- setdiff(ref_levels[seq_len(match(treat, ref_levels) - 1)], base)   # pretests
  out <- lapply(c("turnout", "yes_share", "yes_pe"), function(v) {
    f <- as.formula(sprintf("%s ~ i(ref_id, g, ref = '%s') + other_conc | key + prov^ref_id", v, base))
    m <- feols(f, d, weights = ~aw, cluster = ~key)
    ct <- as.data.table(coeftable(m), keep.rownames = "term")[grepl(":g$", term)]
    ct[, ref_id := sub("ref_id::([0-9A-Z]+):g", "\\1", term)]
    # joint test: are all pretest differences zero?
    w <- wald(m, keep = sprintf("ref_id::(%s):g", paste(pre_refs, collapse = "|")), print = FALSE)
    list(coef = rbind(ct[, .(outcome = v, ref_id, est = Estimate, se = `Std. Error`)],
                      data.table(outcome = v, ref_id = base, est = 0, se = 0)),
         test = data.table(outcome = v, pretests = paste(pre_refs, collapse = ", "),
                           largest_abs_pretest = ct[ref_id %in% pre_refs, max(abs(Estimate))],
                           F = w$stat, p = w$p))
  })
  id <- data.table(group = grp, baseline = base, weighting = if (wgt) "weighted" else "unweighted")
  list(coef = cbind(id, rbindlist(lapply(out, `[[`, "coef"))),
       test = cbind(id, rbindlist(lapply(out, `[[`, "test"))))
}
runs <- list(event_study("conc22", "2022", "2016A", FALSE), event_study("conc22", "2022", "2016A", TRUE),
             event_study("conc20", "2020", "2016D", FALSE), event_study("conc20", "2020", "2016D", TRUE))
es <- rbindlist(lapply(runs, `[[`, "coef")); pt <- rbindlist(lapply(runs, `[[`, "test"))
fwrite(es, file.path(tabs, "event_study.csv")); fwrite(pt, file.path(tabs, "event_study_pretests.csv"))
cat("\nEvent study, 2022 group (percentage points):\n")
print(dcast(es[group == "conc22" & outcome != "yes_pe"], weighting + outcome ~ factor(ref_id, levels = ref_levels),
            value.var = "est", fun.aggregate = function(z) round(100 * z, 2)))
cat("\nJoint tests of the pretests:\n")
print(pt[, .(group, weighting, outcome, pretests, largest_pp = round(100 * largest_abs_pretest, 2),
             F = round(F, 2), p = round(p, 3))])

# ---- Figure: one panel for turnout, one for the YES share ----
# Points are the estimated differences, bars their 95% confidence intervals.
# The shaded column is the referendum held on the day of the mayoral election.
es_figure <- function(grp, treat, base_label, name) {
  x <- es[group == grp & outcome %in% c("turnout", "yes_share")]
  x[, panel := factor(outcome, levels = c("turnout", "yes_share"),
                      labels = c("A. Referendum turnout", "B. YES share of valid votes"))]
  x[, ref := factor(ref_id, levels = ref_levels, labels = two_line[ref_levels])]
  x[, series := factor(weighting, levels = c("unweighted", "weighted"),
                       labels = c("Every municipality counts the same", "Every elector counts the same"))]
  tx <- match(treat, ref_levels)
  lab <- x[ref_id == treat]                     # the two values worth printing on the figure
  lab[, `:=`(txt = sprintf("%+.1f", 100 * est), hj = fifelse(weighting == "unweighted", 1.35, -0.35))]
  dodge <- position_dodge(width = 0.5)
  p <- ggplot(x, aes(ref, 100 * est, colour = series, shape = series, group = series)) +
    annotate("rect", xmin = tx - 0.5, xmax = tx + 0.5, ymin = -Inf, ymax = Inf, fill = "#f1f1ef") +
    geom_hline(yintercept = 0, colour = rule_zero, linewidth = 0.3) +
    geom_linerange(aes(ymin = 100 * (est - 1.96 * se), ymax = 100 * (est + 1.96 * se)),
                   position = dodge, linewidth = 0.5) +
    geom_point(position = dodge, size = 2.1) +
    geom_text(data = lab, aes(label = txt, hjust = hj), position = dodge, colour = ink, size = 2.7,
              show.legend = FALSE) +
    scale_colour_manual(values = c(col_blue, col_orange)) + scale_shape_manual(values = c(16, 17)) +
    facet_wrap(~panel, scales = "free_y") +
    labs(x = NULL, y = sprintf("Difference from %s (percentage points)", base_label))
  save_fig(p, name, height = 3.2)
}
es_figure("conc22", "2022", "April 2016", "figS_event_study_2022")
es_figure("conc20", "2020", "December 2016", "figS_event_study_2020")
cat("\nDone: tables in output/tables/, figures in output/figures/\n")
