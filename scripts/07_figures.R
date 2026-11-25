# =====================================================================
#  07_figures.R -- the two figures of the paper that combine several scripts
#
#  Run from scripts/ after 04, 05 and 06:   Rscript 07_figures.R   (seconds)
#
#  WHAT THIS SCRIPT DOES, IN PLAIN WORDS
#  It reads tables already written by the other scripts and draws:
#
#   Figure 3. Compliers against regular voters, everywhere we can compare
#      them: June 2022 (all questions together and one by one), the other
#      referendums with a quorum (June 2025, June 2009) and the one without a
#      quorum (September 2020). Each row shows two dots, the YES share of
#      compliers' and of regular voters' valid votes; the line between them is
#      the gap. Elector-weighted, as in the paper's headline.
#   Figure 4. What the main result implies for the outcome: national turnout
#      and YES shares in a model-based scenario where every municipality
#      elects its mayor on referendum day (06_bounds_bayes.R). It is an
#      illustration of the main result, with its own assumptions, not a
#      second main result.
#
#  No estimation happens here, so the figures can be redrawn without
#  rerunning the bootstrap or the Bayesian model.
#
#  INPUT : output/tables/main_estimates.csv            (04_main.R)
#          output/tables/other_quorum_referendums.csv  (05_robustness.R)
#          output/tables/h4_universal_concurrency.csv  (06_bounds_bayes.R)
#          output/tables/h4_full_turnout.csv           (06_bounds_bayes.R)
#          output/tables/fig1_lines.csv                (03_descriptives.R)
#          output/tables/ballot_refusal.csv, decomposition.csv (04_main.R)
#  OUTPUT: output/figures/fig3_compliers_regular.(pdf|png)   Figure 3 (wide: slides, README)
#          output/figures/fig4_outcome.(pdf|png)             Figure 4 (wide)
#          output/figures/fig[1-4]_*_col.(pdf|png)           Figures 1 to 4 one column wide (the report)
# =====================================================================

suppressPackageStartupMessages(library(data.table))
source("helpers/plot_style.R")
tabs <- file.path(normalizePath(".."), "output", "tables")

# =====================================================================
# Figure 3: compliers against regular voters
# =====================================================================
main  <- fread(file.path(tabs, "main_estimates.csv"))[weighting == "weighted"]
other <- fread(file.path(tabs, "other_quorum_referendums.csv"))[weighting == "weighted"]
q22 <- c("Q1 Severino law", "Q2 Pre-trial detention", "Q3 Separation of functions",
         "Q4 Judicial councils", "Q5 CSM candidacies")
rows <- rbind(
  main[id == "2022_pooled", .(panel = "June 2022, quorum", row = "Five questions pooled", thetaC, thetaA, gap, gap_lo, gap_hi)],
  main[id %in% paste0("2022_", 1:5), .(panel = "June 2022, quorum", row = q22[as.integer(sub("2022_", "", id))],
                                         thetaC, thetaA, gap, gap_lo, gap_hi)],
  other[spec == "June 2025: mayoral runoffs, five questions",
        .(panel = "Other years, quorum", row = sprintf("June 2025, mayoral runoffs (%d)", n_treated), thetaC, thetaA, gap, gap_lo, gap_hi)],
  other[spec == "June 2009: mayoral runoffs (provinces without provincial runoff)",
        .(panel = "Other years, quorum", row = sprintf("June 2009, mayoral runoffs (%d)", n_treated), thetaC, thetaA, gap, gap_lo, gap_hi)],
  other[spec == "June 2009: provincial runoffs (within region)",
        .(panel = "Other years, quorum", row = sprintf("June 2009, provincial runoffs (%s)", format(n_treated, big.mark = ",")),
          thetaC, thetaA, gap, gap_lo, gap_hi)],
  main[id == "2020", .(panel = "No quorum", row = sprintf("September 2020, seat cut (%d)", n_treated), thetaC, thetaA, gap, gap_lo, gap_hi)])
rows[, panel := factor(panel, levels = c("June 2022, quorum", "Other years, quorum", "No quorum"))]
rows[, row := factor(row, levels = rev(row))]
rows[, glab := sprintf("%+.1f [%+.1f, %+.1f]", 100 * gap, 100 * gap_lo, 100 * gap_hi)]
long <- rbind(rows[, .(panel, row, who = "Compliers", v = thetaC)],
              rows[, .(panel, row, who = "Regular voters", v = thetaA)])
long[, who := factor(who, levels = c("Compliers", "Regular voters"))]
p3 <- ggplot(rows, aes(y = row)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.35) +
  geom_segment(aes(x = 100 * thetaC, xend = 100 * thetaA, yend = row), colour = col_grey, linewidth = 1.6) +
  geom_point(data = long, aes(x = 100 * v, colour = who, shape = who), size = 2.4) +
  geom_text(aes(x = 101, label = glab), hjust = 0, size = 2.6, colour = ink_soft) +
  # column heading, in the top panel only
  geom_text(data = data.table(panel = factor("June 2022, quorum", levels = levels(rows$panel))),
            aes(x = 101, y = Inf, label = "Gap [95% interval]"), inherit.aes = FALSE,
            hjust = 0, vjust = -0.6, size = 2.6, colour = ink, fontface = "bold") +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y") +
  scale_colour_manual(values = c("Compliers" = col_orange, "Regular voters" = col_blue)) +
  scale_shape_manual(values = c("Compliers" = 17, "Regular voters" = 16)) +
  scale_x_continuous(limits = c(30, 125), breaks = seq(30, 100, 10), expand = expansion(mult = c(0.01, 0))) +
  coord_cartesian(clip = "off") +
  labs(x = "YES share of valid votes (%)", y = NULL) +
  theme(panel.grid.major.x = element_line(colour = rule_grid, linewidth = 0.3),
        panel.grid.major.y = element_blank(),
        strip.text.y = element_text(angle = 0, hjust = 0, face = "bold"),
        plot.margin = margin(16, 8, 4, 6))
save_fig(p3, "fig3_compliers_regular", width = 7.2, height = 3.9)

# =====================================================================
# Figure 4: what the main result implies (model-based scenario)
# =====================================================================
uc  <- fread(file.path(tabs, "h4_universal_concurrency.csv"))[variant == "main"]
act <- fread(file.path(tabs, "h4_full_turnout.csv"))[, .(q, turnout, yes = yes_share)]
labs_a <- c("Actual vote", "Mayoral election everywhere,\ndecliners stay away",
            "Mayoral election everywhere,\ndecliners take the ballot")
ta <- data.table(lab = factor(labs_a, levels = rev(labs_a)), who = c("Actual vote", "Model", "Model"),
                 hj = c(0, 1, 0), dx = c(2.5, -2.5, 2.5),    # value labels beside the points, clear of the quorum line
                 est = c(act[q == 1, turnout], uc[q == 1, turnout], uc[q == 1, turnout_dec]),
                 lo = c(NA, uc[q == 1, turnout_lo], uc[q == 1, turnout_dec_lo]),
                 hi = c(NA, uc[q == 1, turnout_hi], uc[q == 1, turnout_dec_hi]))
pA <- ggplot(ta, aes(y = lab)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.4) +
  geom_errorbar(aes(xmin = 100 * lo, xmax = 100 * hi), width = 0, orientation = "y", colour = col_blue,
                linewidth = 0.6, na.rm = TRUE) +
  geom_point(aes(x = 100 * est, colour = who, shape = who), size = 2.4) +
  # after the data layers, so that the y axis is already discrete
  annotate("text", x = 51.5, y = 3.45, label = "quorum (50%)", size = 2.6, colour = ink_soft, hjust = 0) +
  geom_text(aes(x = 100 * est + dx, label = sprintf("%.1f%%", 100 * est), hjust = hj), size = 2.6, colour = ink) +
  scale_colour_manual(values = c("Actual vote" = col_orange, "Model" = col_blue), guide = "none") +
  scale_shape_manual(values = c("Actual vote" = 18, "Model" = 16), guide = "none") +
  scale_x_continuous(limits = c(0, 80), breaks = seq(0, 80, 20)) +
  coord_cartesian(clip = "off") +
  labs(title = "A. National turnout, question 1", x = "% of all electors, Italy and abroad", y = NULL)
yb <- merge(uc[, .(q, yes, yes_lo, yes_hi, lo_b = yes_dec_no, hi_b = yes_dec_yes)], act[, .(q, actual = yes)], by = "q")
yb[, question := factor(q22[q], levels = rev(q22))]
pB <- ggplot(yb, aes(y = question)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.4) +
  geom_segment(aes(x = 100 * lo_b, xend = 100 * hi_b, yend = question,
                   colour = "Decliners take the ballot: all NO to all YES"), linewidth = 3.4) +
  geom_errorbar(aes(xmin = 100 * yes_lo, xmax = 100 * yes_hi), width = 0, orientation = "y", colour = col_blue,
                linewidth = 0.6) +
  geom_point(aes(x = 100 * yes, shape = "Mayoral election everywhere (95% interval)"), colour = col_blue, size = 2.4) +
  geom_point(aes(x = 100 * actual, shape = "Actual vote"), colour = col_orange, size = 2.4) +
  scale_colour_manual(values = c("Decliners take the ballot: all NO to all YES" = col_grey), name = NULL) +
  scale_shape_manual(values = c("Mayoral election everywhere (95% interval)" = 16, "Actual vote" = 18), name = NULL) +
  scale_x_continuous(limits = c(35, 80), breaks = seq(40, 80, 10)) +
  labs(title = "B. YES share of valid votes, by question", x = "% of valid votes", y = NULL) +
  guides(shape = guide_legend(order = 1, override.aes = list(colour = c(col_orange, col_blue))),
         colour = guide_legend(order = 2))
save_fig(pA + pB + plot_layout(widths = c(1, 1.15), guides = "collect") & theme(legend.position = "bottom"),
         "fig4_outcome", width = 7.2, height = 3.3)

# =====================================================================
# Column-width versions of the four figures, for the report
# =====================================================================
# The report sets each figure one column wide (about 8.6 cm), next to the
# text that discusses it. These versions stack the panels vertically and use
# type about the size of the text, so LaTeX does not shrink them. The wide
# versions (fig1_comparison from 03, fig2_ballot_refusal from 04, fig3 and fig4
# above) stay for the slides and the README.
theme_set(theme_paper(base_size = 7.5))
W <- 3.4                                          # inches: one PNAS column
ref_levels <- c("2011", "2016A", "2016D", "2020", "2022", "2025", "2026")
two_line <- c("Jun\n2011", "Apr\n2016", "Dec\n2016", "Sep\n2020", "Jun\n2022", "Jun\n2025", "Mar\n2026")

# ---- Figure 1: the comparison at a glance (numbers from 03_descriptives.R) ----
f1 <- fread(file.path(tabs, "fig1_lines.csv"), colClasses = list(character = "ref_id"))
lv1 <- c("Elected a mayor on 12 June 2022 (744 municipalities)", "Other municipalities of the same provinces")
f1[, grp := factor(fifelse(grepl("^Elected", group), lv1[1], lv1[2]), levels = lv1)]
f1[, ref := factor(ref_id, levels = ref_levels, labels = two_line)]
p1 <- function(v, title, ylim) ggplot(f1, aes(ref, 100 * get(v), colour = grp, shape = grp, group = grp)) +
  annotate("rect", xmin = 4.55, xmax = 5.45, ymin = -Inf, ymax = Inf, fill = "#f1f1ef") +
  geom_line(linewidth = 0.5) + geom_point(size = 1.7) +
  geom_text(data = f1[ref_id == "2022"], aes(label = sprintf("%.0f%%", 100 * get(v))), colour = ink, size = 2.4,
            nudge_x = 0.38, hjust = 0, show.legend = FALSE) +
  scale_colour_manual(values = c(col_orange, col_blue)) + scale_shape_manual(values = c(17, 16)) +
  scale_y_continuous(limits = ylim) + labs(x = NULL, y = NULL, title = title)
save_fig(p1("turnout", "A. Referendum turnout (%)", c(0, 80)) /
           p1("yes_share", "B. YES share of valid votes (%)", c(30, 100)) +
           plot_layout(guides = "collect") & theme(legend.position = "bottom", legend.direction = "vertical"),
         "fig1_comparison_col", width = W, height = 4.0)

# ---- Figure 2: the shortfall and the four groups (numbers from 04_main.R) ----
br <- fread(file.path(tabs, "ballot_refusal.csv"), colClasses = list(character = "id"))[id %in% c("2009", "2020", "2022", "2025")]
br <- br[order(match(id, c("2009", "2020", "2022", "2025")))]
xl <- sprintf("%s\n%s\nn = %s", c("Jun 2009", "Sep 2020", "Jun 2022", "Jun 2025"), ifelse(br$quorum, "quorum", "no quorum"),
              trimws(format(br$municipalities, big.mark = ",")))
br[, x := factor(xl, levels = xl)]
p2a <- ggplot(br, aes(x, 100 * declined_share)) +
  geom_col(fill = col_green, width = 0.45) +
  geom_linerange(aes(ymin = 100 * lo, ymax = 100 * hi), colour = ink, linewidth = 0.35) +
  geom_text(aes(y = 100 * hi, label = sprintf("%.1f%%", 100 * declined_share)), vjust = -0.6, size = 2.4, colour = ink) +
  scale_y_continuous(limits = c(0, 24), expand = expansion(mult = c(0, 0.02))) +
  labs(x = NULL, y = "% of local-election voters", title = "A. Local-election voters minus referendum voters")
dc <- fread(file.path(tabs, "decomposition.csv"))
dc[, group := factor(group, levels = rev(c("Regular voters", "Compliers", "Decliners", "Did not come")))]
dc[, referendum := factor(sub(" (", "\n(", referendum, fixed = TRUE),
                          levels = c("September 2020\n(no quorum)", "June 2022\n(quorum)"))]
setorder(dc, referendum, -group)
dc[, mid := cumsum(share) - share / 2, by = referendum]
p2b <- ggplot(dc, aes(100 * share, referendum, fill = group)) +
  geom_col(width = 0.55, colour = "white", linewidth = 0.6) +
  geom_text(data = dc[share > 0.05], aes(x = 100 * mid, label = sprintf("%.0f%%", 100 * share)), size = 2.4, colour = ink) +
  scale_fill_manual(values = c("Regular voters" = col_blue, "Compliers" = col_orange, "Decliners" = col_green,
                               "Did not come" = col_grey),
                    breaks = c("Regular voters", "Compliers", "Decliners", "Did not come")) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.01))) +
  labs(x = "Share of electors (%)", y = NULL, title = "B. Electors where a mayor was elected that day") +
  guides(fill = guide_legend(nrow = 2)) +
  theme(panel.grid.major.y = element_blank(), legend.position = "bottom")
save_fig(p2a / p2b + plot_layout(heights = c(1.3, 1)), "fig2_ballot_refusal_col", width = W, height = 3.9)

# ---- Figure 3: compliers against regular voters ----
# Row labels are shortened; the gap is printed at the right (its 95% interval
# is in Table 1 and the SI). The three blocks (June 2022; other quorum
# referendums; no quorum) are separated by space.
lab3 <- c("Five questions pooled" = "June 2022, pooled", setNames(q22, q22),
          "June 2025, mayoral runoffs (13)" = "2025 mayoral runoffs", "June 2009, mayoral runoffs (66)" = "2009 mayoral runoffs",
          "June 2009, provincial runoffs (1,516)" = "2009 provincial runoffs",
          "September 2020, seat cut (604)" = "2020, no quorum")
r3 <- copy(rows)[, row := factor(lab3[as.character(row)], levels = rev(unname(lab3)))]
l3 <- rbind(r3[, .(panel, row, who = "Compliers", v = thetaC)], r3[, .(panel, row, who = "Regular voters", v = thetaA)])
l3[, who := factor(who, levels = c("Compliers", "Regular voters"))]
p3c <- ggplot(r3, aes(y = row)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.3) +
  geom_segment(aes(x = 100 * thetaC, xend = 100 * thetaA, yend = row), colour = col_grey, linewidth = 1.3) +
  geom_point(data = l3, aes(x = 100 * v, colour = who, shape = who), size = 1.9) +
  geom_text(aes(x = 92, label = sprintf("%+.1f", 100 * gap)), hjust = 0, size = 2.4, colour = ink_soft) +
  geom_text(data = data.table(panel = factor("June 2022, quorum", levels = levels(rows$panel))),
            aes(x = 92, y = Inf, label = "Gap"), inherit.aes = FALSE, hjust = 0, vjust = -0.7, size = 2.4,
            colour = ink, fontface = "bold") +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y") +
  scale_colour_manual(values = c("Compliers" = col_orange, "Regular voters" = col_blue)) +
  scale_shape_manual(values = c("Compliers" = 17, "Regular voters" = 16)) +
  scale_x_continuous(limits = c(40, 100), breaks = seq(40, 90, 10), expand = expansion(mult = c(0.01, 0))) +
  coord_cartesian(clip = "off") +
  labs(x = "YES share of valid votes (%)", y = NULL) +
  theme(panel.grid.major.x = element_line(colour = rule_grid, linewidth = 0.3), panel.grid.major.y = element_blank(),
        strip.text.y = element_blank(), panel.spacing.y = unit(7, "pt"), plot.margin = margin(12, 6, 3, 4))
save_fig(p3c, "fig3_compliers_regular_col", width = W, height = 3.3)

# ---- Figure 4: the model-based scenario ----
pA4 <- pA + labs(title = "A. National turnout, question 1") + theme_paper(base_size = 7.5)
pB4 <- pB + theme_paper(base_size = 7.5) + guides(shape = guide_legend(order = 1, ncol = 1,
                                                    override.aes = list(colour = c(col_orange, col_blue))),
                                                  colour = guide_legend(order = 2))
save_fig(pA4 / pB4 + plot_layout(heights = c(1, 1.45), guides = "collect") &
           theme(legend.position = "bottom", legend.direction = "vertical", legend.box = "vertical",
                 legend.spacing.y = unit(0, "pt")),
         "fig4_outcome_col", width = W, height = 4.4)
cat("Done: Figures 3 and 4, and column-width versions of Figures 1 to 4, in output/figures/\n")
