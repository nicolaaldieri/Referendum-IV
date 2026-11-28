# =====================================================================
#  make_slide_figures.R -- figures drawn for the final presentation
#
#  Run from presentation/final/:   Rscript make_slide_figures.R   (about 40 s)
#
#  Nothing is re-estimated here. The figures read the tables that the scripts
#  in scripts/ wrote to output/tables/, the panel (for the maps) and the ISTAT
#  boundaries, with the look of the paper (scripts/helpers/plot_style.R).
#  Each figure is saved at the size it has on the slide (a 16:9 slide is about
#  5.6 inches wide inside its margins), so its text is as large on screen as
#  the slide's own small text.
#
#  OUTPUT (figures/, PDF for the slides and PNG for viewing):
#   ep_turnout       turnout in European Parliament elections, EU and Italy, 1979-2024
#   map_2022         where the 744 concurrent municipalities of June 2022 are (no legend:
#                    the slide draws it)
#   map_2022_2020    June 2022 and September 2020 side by side (appendix)
#   fig1_slide       Figure 1 of the paper: concurrent and other municipalities, seven referendums
#   fig2_slide       Figure 2: net shortfall, and the four groups of electors
#   fig3_slide       Figure 3: compliers and regular voters, every referendum (appendix)
#   fig4_slide       Figure 4: the model-based scenario
#   robust_2022      the June 2022 gap across specifications, and after subtracting
#                    the pre-existing differences of each other referendum
#
#  Needs the R package sf (maps), installed from CRAN.
# =====================================================================

suppressPackageStartupMessages({ library(data.table); library(sf) })
root <- normalizePath(file.path("..", ".."))
owd <- setwd(file.path(root, "scripts"))
source("helpers/plot_style.R")
source("helpers/estimation.R")
setwd(owd)
theme_set(theme_paper(base_size = 9))
tab <- function(f, ...) fread(file.path(root, "output", "tables", f), ...)
save_slide <- function(p, name, w, h) {
  f <- file.path("figures", paste0(name, ".pdf"))
  ggsave(f, p, width = w, height = h); fix_pdf_date(f)
  ggsave(sub("pdf$", "png", f), p, width = w, height = h, dpi = 220, bg = "white")
}
dir.create("figures", showWarnings = FALSE)
W <- 5.6                                   # inches: full slide width inside the margins
q22 <- c("Q1 Severino law", "Q2 Pre-trial detention", "Q3 Separation of functions",
         "Q4 Judicial councils", "Q5 CSM candidacies")
grid_x <- theme(panel.grid.major.y = element_blank(),
                panel.grid.major.x = element_line(colour = rule_grid, linewidth = 0.3))

# ---------------------------------------------------------------------
# 1. Turnout in European Parliament elections, 1979-2024
#    Source: European Parliament, results.elections.europa.eu/en/turnout/
#    (final results; "Total EU" row and "Italy IT" row of the table
#    "Turnout by country (%)", consulted 27 November 2026). The EU total
#    covers the member states of each election year.
# ---------------------------------------------------------------------
ep <- data.table(
  year  = c(1979, 1984, 1989, 1994, 1999, 2004, 2009, 2014, 2019, 2024),
  EU    = c(61.99, 58.98, 58.41, 56.67, 49.51, 45.47, 42.97, 42.61, 50.66, 50.74),
  Italy = c(85.65, 82.47, 81.07, 73.60, 69.76, 71.72, 66.47, 57.22, 54.50, 48.31))
epl <- melt(ep, id.vars = "year", variable.name = "who", value.name = "turnout")
epl[, who := factor(who, c("Italy", "EU"), c("Italy", "European Union"))]
ends <- epl[year %in% c(1979, 2024)]
p <- ggplot(epl, aes(year, turnout, colour = who, shape = who)) +
  geom_hline(yintercept = 50, colour = rule_zero, linewidth = 0.3, linetype = "dashed") +
  geom_line(linewidth = 0.7) + geom_point(size = 1.6) +
  geom_text(data = ends, aes(label = sprintf("%.0f%%", turnout),
            vjust = ifelse(who == "Italy" & year == 2024, 1.9, -0.9)), colour = ink,
            size = 2.9, fontface = "bold", show.legend = FALSE) +
  annotate("text", x = 1980, y = 47.6, label = "50% of electors", hjust = 0, size = 2.4, colour = ink_soft) +
  scale_colour_manual(values = c(col_orange, col_blue)) +
  scale_shape_manual(values = c(17, 16)) +
  scale_x_continuous(breaks = c(1979, 1989, 1999, 2009, 2019, 2024)) +
  scale_y_continuous(limits = c(38, 92), breaks = seq(40, 90, 10), labels = function(x) paste0(x, "%")) +
  labs(x = NULL, y = NULL) +
  theme(legend.position = "top", legend.margin = margin(b = -4))
save_slide(p, "ep_turnout", 3.0, 2.45)

# ---------------------------------------------------------------------
# 2. Maps: concurrent municipalities and their comparison group
#    Groups (main sample = ordinary-statute municipalities present in all six
#    referendums 2016-2026):
#      concurrent        elected a mayor on referendum day
#      comparison        main sample, in a province with at least one concurrent municipality
#      not compared      main sample, in a province with none (cannot enter a within-province comparison)
#      outside           special-statute regions, municipalities changed by mergers
#    Boundaries: ISTAT, 1 January 2020 (generalized). A few municipalities created
#    by mergers after 2020 have no polygon of their own and show as "outside".
# ---------------------------------------------------------------------
S <- load_main_sample(root)
a <- S$attr[, .(istat = sprintf("%06d", as.integer(istat)), prov, conc22, conc20)]
grp <- function(z) {
  x <- copy(a); x[, z := get(z)]
  x[, prov_has := any(z == 1), by = prov]
  x[, g := fifelse(z == 1, "concurrent", fifelse(prov_has, "comparison", "not compared"))]
  x[, .(istat, g)]
}
zp <- "/vsizip/%s/Limiti01012020_g/%s"
zipf <- file.path(root, "data", "raw", "covariates", "boundaries", "Limiti01012020_g.zip")
com <- st_read(sprintf(zp, zipf, "Com01012020_g/Com01012020_g_WGS84.shp"), quiet = TRUE)
reg <- st_read(sprintf(zp, zipf, "Reg01012020_g/Reg01012020_g_WGS84.shp"), quiet = TRUE)
com <- st_simplify(com, dTolerance = 150, preserveTopology = TRUE)
reg <- st_simplify(reg, dTolerance = 300, preserveTopology = TRUE)
lev <- c("concurrent", "comparison", "not compared", "outside")
map_fill <- c(col_orange, "#b9c7d9", "#e3e8ee", "#efeee9")   # the slide's legend uses the same colours
map_one <- function(z, title, n_lab) {
  m <- merge(com, grp(z), by.x = "PRO_COM_T", by.y = "istat", all.x = TRUE)
  m$g <- factor(ifelse(is.na(m$g), "outside", m$g), lev,
                c(n_lab, "Comparison: same province", "Province with no concurrent one",
                  "Not in the sample (special statute, mergers)"))
  ggplot() +
    geom_sf(data = m, aes(fill = g), colour = NA) +
    geom_sf(data = reg, fill = NA, colour = "white", linewidth = 0.3) +
    scale_fill_manual(values = map_fill, drop = FALSE) +
    labs(title = title) +
    guides(fill = guide_legend(ncol = 1)) +
    theme_void(base_size = 8) +
    theme(legend.position = "bottom", legend.title = element_blank(),
          legend.text = element_text(colour = ink_soft, size = 7.5),
          legend.key.size = unit(8, "pt"),
          plot.title = element_text(face = "bold", size = 8.5, colour = ink, hjust = 0.5))
}
n22 <- a[conc22 == 1, .N]; n20 <- a[conc20 == 1, .N]
save_slide(map_one("conc22", NULL, "") + theme(legend.position = "none", plot.margin = margin(0, 0, 0, 0)),
           "map_2022", 2.3, 2.75)
m20 <- map_one("conc20", sprintf("September 2020 (%d)", n20), "Mayoral election that day")
m22b <- map_one("conc22", sprintf("June 2022 (%d)", n22), "Mayoral election that day")
save_slide(m22b + m20 + plot_layout(guides = "collect") & theme(legend.position = "bottom") &
             guides(fill = guide_legend(ncol = 2)),
           "map_2022_2020", 4.6, 3.3)

# ---------------------------------------------------------------------
# 3. Figure 1 at slide size: concurrent and other municipalities, seven referendums
#    (output/tables/fig1_lines.csv, written by scripts/03_descriptives.R)
# ---------------------------------------------------------------------
ref_levels <- c("2011", "2016A", "2016D", "2020", "2022", "2025", "2026")
two_line <- c("Jun\n2011", "Apr\n2016", "Dec\n2016", "Sep\n2020", "Jun\n2022", "Jun\n2025", "Mar\n2026")
f1 <- tab("fig1_lines.csv", colClasses = list(character = "ref_id"))
lv1 <- c("Elected a mayor on 12 June 2022 (744)", "Other municipalities of the same provinces (weighted)")
f1[, grp := factor(fifelse(grepl("^Elected", group), lv1[1], lv1[2]), levels = lv1)]
f1[, ref := factor(ref_id, levels = ref_levels, labels = two_line)]
p1 <- function(v, title, ylim) ggplot(f1, aes(ref, 100 * get(v), colour = grp, shape = grp, group = grp)) +
  annotate("rect", xmin = 4.55, xmax = 5.45, ymin = -Inf, ymax = Inf, fill = "#f1f1ef") +
  geom_line(linewidth = 0.7) + geom_point(size = 1.9) +
  geom_text(data = f1[ref_id == "2022"], aes(label = sprintf("%.0f%%", 100 * get(v))), colour = ink, size = 2.9,
            fontface = "bold", nudge_x = 0.36, hjust = 0, show.legend = FALSE) +
  scale_colour_manual(values = c(col_orange, col_blue)) + scale_shape_manual(values = c(17, 16)) +
  scale_y_continuous(limits = ylim) + labs(x = NULL, y = NULL, title = title)
save_slide(p1("turnout", "A. Referendum turnout (%)", c(0, 80)) +
             p1("yes_share", "B. YES share of valid votes (%)", c(30, 100)) +
             plot_layout(guides = "collect") & theme(legend.position = "bottom"),
           "fig1_slide", W, 2.2)

# ---------------------------------------------------------------------
# 4. Figure 2 at slide size: net shortfall in four referendums; the four groups
#    (ballot_refusal.csv and decomposition.csv, written by scripts/04_main.R)
# ---------------------------------------------------------------------
br <- tab("ballot_refusal.csv", colClasses = list(character = "id"))[id %in% c("2009", "2020", "2022", "2025")]
br <- br[order(match(id, c("2009", "2020", "2022", "2025")))]
xl <- sprintf("%s\n%s\nn = %s", c("Jun 2009", "Sep 2020", "Jun 2022", "Jun 2025"),
              ifelse(br$quorum, "quorum", "no quorum"), trimws(format(br$municipalities, big.mark = ",")))
br[, x := factor(xl, levels = xl)]
p2a <- ggplot(br, aes(x, 100 * declined_share)) +
  geom_col(aes(fill = quorum), width = 0.5) +
  geom_linerange(aes(ymin = 100 * lo, ymax = 100 * hi), colour = ink, linewidth = 0.35) +
  geom_text(aes(y = pmax(100 * hi, 100 * declined_share), label = sprintf("%.1f%%", 100 * declined_share)),
            vjust = -0.5, size = 2.9, fontface = "bold", colour = ink) +
  scale_fill_manual(values = c("TRUE" = col_green, "FALSE" = col_blue), guide = "none") +
  scale_y_continuous(limits = c(0, 23), expand = expansion(mult = c(0, 0.02))) +
  labs(x = NULL, y = NULL, title = "A. Net shortfall (%)")
dc <- tab("decomposition.csv")
dc[, group := factor(group, levels = rev(c("Regular voters", "Compliers", "Decliners", "Did not come")))]
dc[, referendum := factor(sub(" (", "\n(", referendum, fixed = TRUE),
                          levels = c("September 2020\n(no quorum)", "June 2022\n(quorum)"))]
setorder(dc, referendum, -group)
dc[, mid := cumsum(share) - share / 2, by = referendum]
p2b <- ggplot(dc, aes(100 * share, referendum, fill = group)) +
  geom_col(width = 0.6, colour = "white", linewidth = 0.6) +
  geom_text(data = dc[share > 0.05], aes(x = 100 * mid, label = sprintf("%.0f", 100 * share)),
            size = 2.9, fontface = "bold", colour = ink) +
  scale_fill_manual(values = c("Regular voters" = col_blue, "Compliers" = col_orange, "Decliners" = col_green,
                               "Did not come" = col_grey),
                    breaks = c("Regular voters", "Compliers", "Decliners", "Did not come")) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.01))) +
  labs(x = NULL, y = NULL, title = "B. Per 100 electors where a mayor was elected") +
  guides(fill = guide_legend(nrow = 1)) +
  theme(panel.grid.major.y = element_blank(), legend.position = "bottom")
save_slide(p2a + p2b + plot_layout(widths = c(1, 1.3), guides = "collect") & theme(legend.position = "bottom"), "fig2_slide", W, 2.25)

# ---------------------------------------------------------------------
# 5. Figure 3 at slide size (appendix, beside text): compliers and regular voters
#    (main_estimates.csv, other_quorum_referendums.csv)
# ---------------------------------------------------------------------
main  <- tab("main_estimates.csv")[weighting == "weighted"]
other <- tab("other_quorum_referendums.csv")[weighting == "weighted"]
rows <- rbind(
  main[id == "2022_pooled", .(panel = "2022", row = "2022, pooled", thetaC, thetaA, gap)],
  main[id %in% paste0("2022_", 1:5), .(panel = "2022", row = sub(" .*", "", q22[as.integer(sub("2022_", "", id))]),
                                         thetaC, thetaA, gap)],
  other[spec == "June 2025: mayoral runoffs, five questions", .(panel = "other", row = "2025 mayoral runoffs", thetaC, thetaA, gap)],
  other[spec == "June 2009: mayoral runoffs (provinces without provincial runoff)",
        .(panel = "other", row = "2009 mayoral runoffs", thetaC, thetaA, gap)],
  other[spec == "June 2009: provincial runoffs (within region)", .(panel = "other", row = "2009 provincial runoffs", thetaC, thetaA, gap)],
  main[id == "2020", .(panel = "none", row = "2020, no quorum", thetaC, thetaA, gap)])
stopifnot(nrow(rows) == 10)
rows[, panel := factor(panel, c("2022", "other", "none"))]
rows[, row := factor(row, levels = rev(row))]
long <- rbind(rows[, .(panel, row, who = "Compliers", v = thetaC)], rows[, .(panel, row, who = "Regular voters", v = thetaA)])
long[, who := factor(who, levels = c("Compliers", "Regular voters"))]
p3 <- ggplot(rows, aes(y = row)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.3) +
  geom_segment(aes(x = 100 * thetaC, xend = 100 * thetaA, yend = row), colour = col_grey, linewidth = 1.4) +
  geom_point(data = long, aes(x = 100 * v, colour = who, shape = who), size = 1.9) +
  geom_text(aes(x = 93, label = sprintf("%+.1f", 100 * gap)), hjust = 0, size = 2.6, colour = ink_soft) +
  geom_text(data = data.table(panel = factor("2022", levels = levels(rows$panel))),
            aes(x = 93, y = Inf, label = "Gap"), inherit.aes = FALSE, hjust = 0, vjust = -0.7, size = 2.6,
            colour = ink, fontface = "bold") +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y") +
  scale_colour_manual(values = c("Compliers" = col_orange, "Regular voters" = col_blue)) +
  scale_shape_manual(values = c("Compliers" = 17, "Regular voters" = 16)) +
  scale_x_continuous(limits = c(40, 100), breaks = seq(40, 90, 10), expand = expansion(mult = c(0.01, 0))) +
  coord_cartesian(clip = "off") +
  labs(x = "YES share of valid votes (%)", y = NULL) + grid_x +
  theme(strip.text.y = element_blank(), panel.spacing.y = unit(6, "pt"), plot.margin = margin(12, 6, 3, 4))
save_slide(p3, "fig3_slide", 3.0, 2.9)

# ---------------------------------------------------------------------
# 6. Figure 4 at slide size: the model-based scenario
#    (h4_universal_concurrency.csv, h4_full_turnout.csv, written by scripts/06_bounds_bayes.R)
# ---------------------------------------------------------------------
uc  <- tab("h4_universal_concurrency.csv")[variant == "main"]
act <- tab("h4_full_turnout.csv")[, .(q, turnout, yes = yes_share)]
labs_a <- c("Actual vote", "Mayor everywhere,\ndecliners stay away", "Mayor everywhere,\ndecliners take ballot")
ta <- data.table(lab = factor(labs_a, levels = rev(labs_a)), who = c("Actual vote", "Model", "Model"),
                 hj = c(0, 1, 0), dx = c(3, -3, 3),
                 est = c(act[q == 1, turnout], uc[q == 1, turnout], uc[q == 1, turnout_dec]),
                 lo = c(NA, uc[q == 1, turnout_lo], uc[q == 1, turnout_dec_lo]),
                 hi = c(NA, uc[q == 1, turnout_hi], uc[q == 1, turnout_dec_hi]))
pA <- ggplot(ta, aes(y = lab)) +
  geom_vline(xintercept = 50, colour = corange <- col_orange, linetype = "dashed", linewidth = 0.45) +
  geom_errorbar(aes(xmin = 100 * lo, xmax = 100 * hi), width = 0, orientation = "y", colour = col_blue,
                linewidth = 0.6, na.rm = TRUE) +
  geom_point(aes(x = 100 * est, colour = who, shape = who), size = 2.2) +
  annotate("text", x = 51.5, y = 3.45, label = "quorum", size = 2.5, colour = ink_soft, hjust = 0) +
  geom_text(aes(x = 100 * est + dx, label = sprintf("%.1f%%", 100 * est), hjust = hj), size = 2.8,
            fontface = "bold", colour = ink) +
  scale_colour_manual(values = c("Actual vote" = ink_soft, "Model" = col_blue), guide = "none") +
  scale_shape_manual(values = c("Actual vote" = 18, "Model" = 16), guide = "none") +
  scale_x_continuous(limits = c(0, 80), breaks = seq(0, 80, 20)) +
  coord_cartesian(clip = "off") + grid_x +
  labs(title = "A. National turnout, Q1 (% of electors)", x = NULL, y = NULL)
yb <- merge(uc[, .(q, yes, yes_lo, yes_hi, lo_b = yes_dec_no, hi_b = yes_dec_yes)], act[, .(q, actual = yes)], by = "q")
yb[, question := factor(q22[q], levels = rev(q22))]
pB <- ggplot(yb, aes(y = question)) +
  geom_vline(xintercept = 50, colour = rule_zero, linetype = "dashed", linewidth = 0.4) +
  geom_segment(aes(x = 100 * lo_b, xend = 100 * hi_b, yend = question,
                   colour = "Decliners vote: all NO to all YES"), linewidth = 3.2) +
  geom_errorbar(aes(xmin = 100 * yes_lo, xmax = 100 * yes_hi), width = 0, orientation = "y", colour = col_blue,
                linewidth = 0.6) +
  geom_point(aes(x = 100 * yes, shape = "Mayor everywhere (95% interval)"), colour = col_blue, size = 2.2) +
  geom_point(aes(x = 100 * actual, shape = "Actual vote"), colour = ink_soft, size = 2.2) +
  scale_colour_manual(values = c("Decliners vote: all NO to all YES" = col_grey), name = NULL) +
  scale_shape_manual(values = c("Mayor everywhere (95% interval)" = 16, "Actual vote" = 18), name = NULL) +
  scale_x_continuous(limits = c(35, 80), breaks = seq(40, 80, 10)) + grid_x +
  labs(title = "B. YES share of valid votes (%)", x = NULL, y = NULL) +
  guides(shape = guide_legend(order = 1, override.aes = list(colour = c(ink_soft, col_blue))),
         colour = guide_legend(order = 2))
save_slide(pA + pB + plot_layout(widths = c(1, 1.1), guides = "collect") & theme(legend.position = "bottom"),
           "fig4_slide", W, 2.15)

# ---------------------------------------------------------------------
# 7. Robustness of the June 2022 gap
#    A: every specification of output/tables/robustness_2022.csv, with its 95%
#       bootstrap interval, elector-weighted and unweighted.
#    B: the gap after subtracting the pre-existing differences that the 2022
#       group showed in each referendum where it held no mayoral election
#       (output/tables/sensitivity_pretests.csv). These are point estimates
#       under an assumed violation; March 2026 also has a bootstrap interval
#       (sensitivity_march2026_interval.csv).
# ---------------------------------------------------------------------
theme_set(theme_paper(base_size = 8))
rb <- tab("robustness_2022.csv")
short <- c("Main specification" = "Main specification",
           "Standard errors clustered by province" = "Errors clustered by province",
           "Baseline: April 2016 and June 2025" = "Baseline: Apr 2016 + Jun 2025",
           "Baseline: June 2011 and April 2016" = "Baseline: Jun 2011 + Apr 2016",
           "No fixed effects" = "No fixed effects",
           "Region fixed effects" = "Region fixed effects",
           "Province x size-class fixed effects" = "Province x size-class effects",
           "Regular five-year calendar only" = "Regular five-year calendar only",
           "Instrument: voted for mayor in June 2017" = "Instrument: mayor elected Jun 2017",
           "Stable electorate (no mergers)" = "No mergers",
           "Fewer than 15,000 electors" = "Fewer than 15,000 electors",
           "Adding Sardinia" = "Adding Sardinia",
           "Pre-treatment covariates" = "Pre-treatment covariates",
           "Questions 2 to 5 only (without the Severino law)" = "Without Q1 (Severino law)")
stopifnot(all(rb$spec %in% names(short)))
rb[, lab := factor(short[spec], rev(unname(short)))]
wl <- c("Elector-weighted (headline)", "Unweighted")
rb[, w := factor(weighting, c("weighted", "unweighted"), wl)]
dodge <- position_dodge(width = 0.65)
pa <- ggplot(rb, aes(100 * gap, lab, colour = w, shape = w)) +
  geom_vline(xintercept = 0, colour = rule_zero, linewidth = 0.4) +
  geom_errorbar(aes(xmin = 100 * gap_lo, xmax = 100 * gap_hi), width = 0, orientation = "y",
                linewidth = 0.45, position = dodge) +
  geom_point(size = 1.5, position = dodge) +
  scale_colour_manual(values = c(col_orange, col_blue)) +
  scale_shape_manual(values = c(17, 16)) +
  scale_x_continuous(limits = c(-28, 12), breaks = seq(-25, 10, 5)) +
  labs(title = "A. Specifications (95% intervals)", x = "Gap (points)", y = NULL) + grid_x

sp <- tab("sensitivity_pretests.csv")
si <- tab("sensitivity_march2026_interval.csv")
keep <- c("As estimated", "Placebo: June 2011", "Placebo: December 2016", "Placebo: September 2020",
          "Placebo: June 2025", "Placebo: March 2026", "Worst case: smallest gap")
sp <- sp[case %in% keep]
stopifnot(nrow(sp) == 2 * length(keep))
sp <- merge(sp, si[, .(weighting, case, gap_lo, gap_hi)], by = c("weighting", "case"), all.x = TRUE)
slab <- c("As estimated" = "As estimated", "Placebo: June 2011" = "Jun 2011",
          "Placebo: December 2016" = "Dec 2016", "Placebo: September 2020" = "Sep 2020",
          "Placebo: June 2025" = "Jun 2025", "Placebo: March 2026" = "Mar 2026 (after)",
          "Worst case: smallest gap" = "Least favourable")
sp[, lab := factor(slab[case], rev(unname(slab)))]
sp[, w := factor(weighting, c("weighted", "unweighted"), wl)]
pb <- ggplot(sp, aes(100 * gap, lab, colour = w, shape = w)) +
  geom_vline(xintercept = 0, colour = rule_zero, linewidth = 0.4) +
  geom_errorbar(aes(xmin = 100 * gap_lo, xmax = 100 * gap_hi), width = 0, linewidth = 0.45, orientation = "y",
                position = dodge, na.rm = TRUE) +
  geom_point(size = 1.5, position = dodge) +
  scale_colour_manual(values = c(col_orange, col_blue)) +
  scale_shape_manual(values = c(17, 16)) +
  scale_x_continuous(limits = c(-28, 12), breaks = seq(-25, 10, 5)) +
  labs(title = "B. Pre-existing differences removed", x = "Gap (points)", y = NULL) + grid_x
save_slide(pa + pb + plot_layout(widths = c(1, 0.8), guides = "collect") & theme(legend.position = "bottom"),
           "robust_2022", W, 2.45)

cat("Slide figures written to presentation/final/figures/\n")
