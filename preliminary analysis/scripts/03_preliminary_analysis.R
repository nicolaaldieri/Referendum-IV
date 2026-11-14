# =====================================================================
#  03_preliminary_analysis.R -- balance, event study, IV (Wald/2SLS),
#  heterogeneity, robustness and counterfactuals
#
#  Run from scripts/ after 02_build_panel.R:   Rscript 03_preliminary_analysis.R
#  Input : data/processed/panel.csv.gz, referendum_long.csv.gz, raw national files
#  Output: output/tables/*.csv and *.tex (LaTeX fragments used by the report),
#          output/figures/*.pdf
#
#  Main specification (fixed before looking at the IV estimates):
#    sample   = ordinary-statute municipalities present in all six referendums 2016-2026
#    design   = two-period first difference: target referendum minus a baseline
#               referendum without concurrent elections (April 2016 for the
#               abrogative 2022/2025 votes; December 2016 for the constitutional 2020 vote)
#    FE       = province (i.e. municipality FE + province-by-period FE)
#    weights  = none (municipality is the unit); elector weights as robustness
#    SE       = heteroskedasticity-robust (= clustered by municipality); province
#               clusters as robustness
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(fixest)
  library(ggplot2)
  library(patchwork)
  library(readxl)
})
set.seed(20261104)
setFixest_notes(FALSE)

root <- normalizePath("..")
proc <- file.path(root, "data", "processed")
ext  <- file.path(root, "data", "raw", "eligendo", "extracted")
figs <- file.path(root, "output", "figures"); dir.create(figs, recursive = TRUE, showWarnings = FALSE)
tabs <- file.path(root, "output", "tables");  dir.create(tabs, recursive = TRUE, showWarnings = FALSE)

col_t <- "#0046AD"; col_c <- "#C46A00"; col_g <- "#5A6270"; col_k <- "#1E7B4F"
theme_set(theme_minimal(base_size = 10) +
          theme(panel.grid.minor = element_blank(),
                panel.grid.major = element_line(colour = "grey90", linewidth = 0.3),
                plot.title = element_text(face = "bold", size = 10),
                legend.position = "bottom", strip.text = element_text(face = "bold")))
B_REPS <- 400   # bootstrap replications for derived quantities

f1 <- function(x, d = 1) formatC(x, format = "f", digits = d)
pct <- function(x, d = 1) f1(100 * x, d)

pan <- fread(file.path(proc, "panel.csv.gz"))
pan[, prov := sub("^[^|]*\\|([^|]*)\\|.*$", "\\1", key)]
pan[, reg  := sub("\\|.*$", "", key)]

# municipality attributes (time-invariant, from 2022 rows)
attr <- pan[ref_id == "2022" & q == 1, .(key, prov, reg, macro, e22 = electors, e16,
                                          v2012, v2015, v2016, v2017, v2018, v2019,
                                          conc22, conc20, conc25, balanced, stable_size,
                                          n_cand, margin, m_turnout,
                                          sh18_m5s, sh18_lega, sh18_pd, sh18_fi, sh18_fdi,
                                          sh18_right)]
attr[, sizebin := cut(e22, c(0, 1000, 3000, 10000, 30000, Inf),
                      labels = c("<1k", "1-3k", "3-10k", "10-30k", ">30k"), right = FALSE)]
B <- pan[balanced == 1]
cat("Balanced municipalities:", uniqueN(B$key), "\n")

# ---------------------------------------------------------------------
# helpers: municipality-level outcomes for a referendum (and question)
# ---------------------------------------------------------------------
get_out <- function(r, qq = NULL, data = B) {
  x <- data[ref_id == r]
  if (!is.null(qq)) x <- x[q %in% qq]
  x[, .(turnout = mean(turnout), yes_pe = mean(yes_pe), no_pe = mean(no_pe),
        valid_pe = mean(valid_pe), bi_pe = mean(blankinv_pe), electors = mean(electors),
        yes = sum(yes), no = sum(no), voters = mean(voters), conc = max(concurrent)), by = key]
}
make_fd <- function(target, tq = NULL, base = "2016A", data = B) {
  tg <- get_out(target, tq, data)
  bs <- rbindlist(lapply(base, function(b) get_out(b, NULL, data)))
  bs <- bs[, lapply(.SD, mean), by = key, .SDcols = c("turnout", "yes_pe", "no_pe", "valid_pe", "bi_pe")]
  d <- merge(tg, bs, by = "key", suffixes = c("", "_b"))
  d[, `:=`(dT = turnout - turnout_b, dY = yes_pe - yes_pe_b, dN = no_pe - no_pe_b,
           dV = valid_pe - valid_pe_b, dB = bi_pe - bi_pe_b)]
  merge(d, attr[, !c("balanced")], by = "key")
}

# fast within-group (FE) slope of y on binary z, optional weights
fast_rho <- function(y, z, g, w = NULL) {
  if (is.null(w)) w <- rep(1, length(y))
  if (is.null(g)) g <- rep(1L, length(y))
  dt <- data.table(y = y, z = z, g = g, w = w)
  dt[, `:=`(yt = y - sum(w * y) / sum(w), zt = z - sum(w * z) / sum(w)), by = g]
  dt[, sum(w * zt * yt) / sum(w * zt^2)]
}
derived <- function(d, z = "conc", fe = "prov", w = NULL) {
  ww <- if (is.null(w)) NULL else d[[w]]
  g  <- if (is.null(fe)) NULL else d[[fe]]
  rT <- fast_rho(d$dT, d[[z]], g, ww); rY <- fast_rho(d$dY, d[[z]], g, ww)
  rN <- fast_rho(d$dN, d[[z]], g, ww); rB <- fast_rho(d$dB, d[[z]], g, ww)
  rV <- rY + rN
  tr <- d[[z]] == 1
  wt <- if (is.null(ww)) rep(1, sum(tr)) else ww[tr]
  Y1 <- sum(wt * d$yes_pe[tr]) / sum(wt); V1 <- sum(wt * d$valid_pe[tr]) / sum(wt)
  thC <- rY / rV; thA <- (Y1 - rY) / (V1 - rV)
  c(pi = rT, rhoY = rY, rhoN = rN, rhoB = rB, thetaC = thC, thetaA = thA, gap = thC - thA,
    bi_share = rB / rT, valid_rate = rV / rT)
}
boot_derived <- function(d, z = "conc", fe = "prov", w = NULL, cl = "key", R = B_REPS) {
  ids <- unique(d[[cl]])
  idx <- split(seq_len(nrow(d)), d[[cl]])
  t(sapply(seq_len(R), function(b) {
    s <- sample(ids, length(ids), replace = TRUE)
    rows <- unlist(idx[as.character(s)], use.names = FALSE)
    db <- d[rows]
    if (cl != "key" && !is.null(fe) && fe == "prov") {
      # resampled provinces enter as distinct FE groups
      db[, prov := paste(prov, rep(seq_along(s), lengths(idx[as.character(s)])))]
    }
    derived(db, z, fe, w)
  }))
}

# main estimator: fixest for first stage, reduced forms and 2SLS; bootstrap for
# derived quantities (always-taker share and gap)
est <- function(d, z = "conc", fe = "prov", w = NULL, cl = "key", label = "", R = B_REPS) {
  rhs_fe <- if (is.null(fe)) "" else paste0(" | ", fe)
  wf <- if (is.null(w)) NULL else as.formula(paste0("~", w))
  cf <- as.formula(paste0("~", cl))
  fs  <- feols(as.formula(paste0("dT ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  rfY <- feols(as.formula(paste0("dY ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  rfN <- feols(as.formula(paste0("dN ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  rfB <- feols(as.formula(paste0("dB ~ ", z, rhs_fe)), d, weights = wf, cluster = cf)
  ivfe <- if (is.null(fe)) " | " else paste0(" | ", fe, " | ")
  ivC <- feols(as.formula(paste0("dY ~ 1", ivfe, "dV ~ ", z)), d, weights = wf, cluster = cf)
  ivY <- feols(as.formula(paste0("dY ~ 1", ivfe, "dT ~ ", z)), d, weights = wf, cluster = cf)
  ivB <- feols(as.formula(paste0("dB ~ 1", ivfe, "dT ~ ", z)), d, weights = wf, cluster = cf)
  dv <- derived(d, z, fe, w)
  bt <- boot_derived(d, z, fe, w, cl, R)
  se <- apply(bt, 2, sd, na.rm = TRUE)
  q  <- apply(bt, 2, quantile, probs = c(0.025, 0.975), na.rm = TRUE)
  data.table(label = label, n = nobs(fs), n_treated = sum(d[[z]]),
             pi = coef(fs)[z], pi_se = se(fs)[z], F = (coef(fs)[z] / se(fs)[z])^2,
             rhoY = coef(rfY)[z], rhoY_se = se(rfY)[z], rhoN = coef(rfN)[z], rhoN_se = se(rfN)[z],
             rhoB = coef(rfB)[z], rhoB_se = se(rfB)[z],
             thetaC = coef(ivC)["fit_dV"], thetaC_se = se(ivC)["fit_dV"],
             thetaC_lo = q[1, "thetaC"], thetaC_hi = q[2, "thetaC"],
             yes_of_compliers = coef(ivY)["fit_dT"], yes_of_compliers_se = se(ivY)["fit_dT"],
             bi_share = coef(ivB)["fit_dT"], bi_share_se = se(ivB)["fit_dT"],
             thetaA = dv["thetaA"], thetaA_se = se["thetaA"],
             gap = dv["gap"], gap_se = se["gap"], gap_lo = q[1, "gap"], gap_hi = q[2, "gap"],
             valid_rate = dv["valid_rate"])
}

# =====================================================================
# 1. Descriptive table of referendums
# =====================================================================
desc <- pan[, .(date = date[1], kind = kind[1], quorum = quorum[1], nq = uniqueN(q),
                electors = sum(electors[q == min(q)]), voters = sum(voters[q == min(q)]),
                yes = sum(yes), no = sum(no),
                n_mun = uniqueN(key), n_conc = uniqueN(key[concurrent == 1])), by = ref_id]
desc[, `:=`(turnout = voters / electors, yes_share = yes / (yes + no))]
setorder(desc, date)
fwrite(desc, file.path(tabs, "descriptive_referendums.csv"))
label_ref <- c("2011" = "June 2011 (water, nuclear)", "2016A" = "April 2016 (offshore drilling)",
               "2016D" = "December 2016 (constitutional reform)", "2020" = "September 2020 (seat cut)",
               "2022" = "June 2022 (justice, 5 questions)", "2025" = "June 2025 (labour, citizenship)",
               "2026" = "March 2026 (justice reform)")
writeLines(desc[, sprintf("%s & %s & %s & %d & %s & %s & %s \\\\", label_ref[ref_id],
                          ifelse(kind == "abrogative", "Abrogative", "Constitutional"),
                          ifelse(quorum, "Yes", "No"), nq, format(n_mun, big.mark = ","),
                          paste0(pct(turnout), " / ", pct(yes_share)),
                          ifelse(n_conc > 0, format(n_conc, big.mark = ","), "--"))],
           file.path(tabs, "tab_descriptive.tex"))

# =====================================================================
# 2. Balance (2022 concurrency) on pre-treatment characteristics
# =====================================================================
pre <- merge(get_out("2016A")[, .(key, t16a = turnout, y16a = yes / (yes + no))],
             get_out("2016D")[, .(key, t16d = turnout, y16d = yes / (yes + no))], by = "key")
pre <- merge(pre, get_out("2011")[, .(key, t11 = turnout, y11 = yes / (yes + no))], by = "key", all.x = TRUE)
pre <- merge(pre, attr, by = "key")
pre[, `:=`(loge = log(e16), north = as.integer(macro == "North"), south = as.integer(macro == "South"))]
bal_vars <- c(loge = "Log electors (2016)", t11 = "Turnout June 2011", y11 = "YES share June 2011",
              t16a = "Turnout April 2016", y16a = "YES share April 2016",
              t16d = "Turnout Dec. 2016", y16d = "YES share Dec. 2016",
              sh18_m5s = "Five Star Movement 2018", sh18_lega = "League 2018", sh18_pd = "Democratic Party 2018",
              sh18_fi = "Forza Italia 2018", sh18_fdi = "Brothers of Italy 2018",
              north = "North", south = "South")
balance <- function(dd, z) rbindlist(lapply(names(bal_vars), function(v) {
  x <- dd[!is.na(get(v))]
  m1 <- x[get(z) == 1, mean(get(v))]; m0 <- x[get(z) == 0, mean(get(v))]
  sdp <- sqrt((x[get(z) == 1, var(get(v))] + x[get(z) == 0, var(get(v))]) / 2)
  fe <- if (v %in% c("north", "south")) feols(as.formula(paste(v, "~", z)), x, vcov = "hetero") else
    feols(as.formula(paste(v, "~", z, "| prov")), x, vcov = "hetero")
  data.table(var = v, label = bal_vars[v], mean_t = m1, mean_c = m0, std_diff = (m1 - m0) / sdp,
             within = coef(fe)[z], within_se = se(fe)[z])
}))
bal22 <- balance(pre, "conc22")
bal17 <- balance(pre, "v2017")
fwrite(bal22, file.path(tabs, "balance_conc22.csv")); fwrite(bal17, file.path(tabs, "balance_v2017.csv"))
fmtv <- function(v, x) if (v %in% c("loge")) f1(x, 2) else pct(x)
writeLines(sapply(seq_len(nrow(bal22)), function(i) {
  b <- bal22[i]; c17 <- bal17[i]
  sprintf("%s & %s & %s & %s & %s (%s) & %s (%s) \\\\", b$label, fmtv(b$var, b$mean_t), fmtv(b$var, b$mean_c),
          f1(b$std_diff, 2), fmtv(b$var, b$within), fmtv(b$var, b$within_se),
          fmtv(c17$var, c17$within), fmtv(c17$var, c17$within_se))
}), file.path(tabs, "tab_balance.tex"))

# =====================================================================
# 3. Raw means and event study (2022 concurrency group)
# =====================================================================
refs_es <- c("2011", "2016A", "2016D", "2020", "2022", "2025", "2026")
mr <- B[ref_id %in% refs_es, .(turnout = mean(turnout), yes_share = sum(yes) / sum(yes + no),
                               yes_pe = mean(yes_pe), conc = max(concurrent)),
        by = .(key, ref_id)]
mr <- merge(mr, attr[, .(key, prov, conc22, conc20, conc25, v2017)], by = "key")
mr[, group := fifelse(conc22 == 1, "Mayoral election on 12 June 2022",
                      fifelse(conc20 == 1, "Mayoral election on 20 Sept. 2020", "Other municipalities"))]
raw <- mr[, .(turnout = mean(turnout), yes_share = mean(yes_share), n = .N), by = .(ref_id, group)]
raw[, ref_id := factor(ref_id, levels = refs_es)]
fwrite(raw, file.path(tabs, "raw_means_by_group.csv"))
lab_x <- c("2011" = "Jun 2011\nabrog.", "2016A" = "Apr 2016\nabrog.", "2016D" = "Dec 2016\nconst.",
           "2020" = "Sep 2020\nconst.", "2022" = "Jun 2022\nabrog.", "2025" = "Jun 2025\nabrog.",
           "2026" = "Mar 2026\nconst.")
gcols <- c("Mayoral election on 12 June 2022" = col_t, "Mayoral election on 20 Sept. 2020" = col_c,
           "Other municipalities" = col_g)
p1 <- ggplot(raw, aes(ref_id, 100 * turnout, colour = group, group = group, shape = group)) +
  geom_line(linewidth = 0.6) + geom_point(size = 2.2) +
  scale_colour_manual(values = gcols, name = NULL) + scale_shape_manual(values = c(16, 17, 15), name = NULL) +
  scale_x_discrete(labels = lab_x) + labs(x = NULL, y = "Turnout (%)", title = "A. Referendum turnout") +
  coord_cartesian(ylim = c(0, 80))
p2 <- ggplot(raw, aes(ref_id, 100 * yes_share, colour = group, group = group, shape = group)) +
  geom_line(linewidth = 0.6) + geom_point(size = 2.2) +
  scale_colour_manual(values = gcols, name = NULL) + scale_shape_manual(values = c(16, 17, 15), name = NULL) +
  scale_x_discrete(labels = lab_x) + labs(x = NULL, y = "YES share of valid votes (%)", title = "B. YES share") +
  coord_cartesian(ylim = c(30, 100))
ggsave(file.path(figs, "fig_raw_means.pdf"), p1 + p2 + plot_layout(guides = "collect") &
         theme(legend.position = "bottom"), width = 7.2, height = 3.4)

# event study: municipality FE + province-by-referendum FE, base April 2016;
# concurrency of other municipalities in 2020/2025 controlled for
mr[, other_conc := as.integer(conc == 1 & ref_id != "2022")]
mr[, ref_id := factor(ref_id, levels = refs_es)]
es <- rbindlist(lapply(c("turnout", "yes_share", "yes_pe"), function(v) {
  m <- feols(as.formula(paste(v, "~ i(ref_id, conc22, ref = '2016A') + other_conc | key + prov^ref_id")),
             mr, cluster = ~key)
  ct <- as.data.table(coeftable(m), keep.rownames = "term")[grepl("conc22", term)]
  ct[, ref_id := sub("ref_id::([0-9A-Z]+):conc22", "\\1", term)]
  rbind(ct[, .(outcome = v, ref_id, est = Estimate, se = `Std. Error`)],
        data.table(outcome = v, ref_id = "2016A", est = 0, se = 0))
}))
es[, ref_id := factor(ref_id, levels = refs_es)]
es[, outcome := factor(outcome, levels = c("turnout", "yes_share", "yes_pe"))]
fwrite(es, file.path(tabs, "event_study_conc22.csv"))
lab_o <- c(turnout = "A. Turnout (pp)", yes_share = "B. YES share of valid votes (pp)",
           yes_pe = "C. YES votes per elector (pp)")
pe <- ggplot(es, aes(ref_id, 100 * est)) +
  geom_hline(yintercept = 0, colour = col_g, linewidth = 0.4) +
  geom_vline(xintercept = 5, colour = col_c, linetype = "dashed", linewidth = 0.4) +
  geom_errorbar(aes(ymin = 100 * (est - 1.96 * se), ymax = 100 * (est + 1.96 * se)), width = 0.15,
                colour = col_t) +
  geom_point(colour = col_t, size = 2) +
  facet_wrap(~outcome, scales = "free_y", labeller = as_labeller(lab_o)) +
  scale_x_discrete(labels = c("2011" = "Jun 11", "2016A" = "Apr 16", "2016D" = "Dec 16", "2020" = "Sep 20",
                              "2022" = "Jun 22", "2025" = "Jun 25", "2026" = "Mar 26")) +
  labs(x = NULL, y = "Difference vs. April 2016 (pp)") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(figs, "fig_event_study.pdf"), pe, width = 7.4, height = 3.0)

# distribution of turnout, 2022 and 2025, by 2022 group
dist <- B[ref_id %in% c("2016A", "2022", "2025") & q == 1, .(key, ref_id, turnout)]
dist <- merge(dist, attr[, .(key, conc22)], by = "key")
dist[, grp := fifelse(conc22 == 1, "Mayoral election on 12 June 2022", "Other municipalities")]
dist[, ref_lab := factor(c("2016A" = "April 2016 (no concurrency)", "2022" = "June 2022",
                           "2025" = "June 2025 (treatment removed)")[ref_id],
                         levels = c("April 2016 (no concurrency)", "June 2022", "June 2025 (treatment removed)"))]
pd <- ggplot(dist, aes(100 * turnout, fill = grp)) +
  geom_density(alpha = 0.45, colour = NA, adjust = 0.8) +
  facet_wrap(~ref_lab, nrow = 1) +
  scale_fill_manual(values = c(col_t, col_g), name = NULL) +
  labs(x = "Municipal turnout (%)", y = "Density") + coord_cartesian(xlim = c(0, 90))
ggsave(file.path(figs, "fig_turnout_density.pdf"), pd, width = 7.2, height = 2.8)

# =====================================================================
# 4. IV estimates by question (main specification)
# =====================================================================
q22 <- c("Q1 Severino law", "Q2 Pre-trial detention", "Q3 Separation of careers",
         "Q4 Judicial councils", "Q5 CSM candidacies")
q25 <- c("Q1 Dismissals (Jobs Act)", "Q2 Small-firm dismissals", "Q3 Fixed-term contracts",
         "Q4 Contractor liability", "Q5 Citizenship (10 to 5 yrs)")
res <- list()
for (k in 1:5) res[[paste0("2022_", k)]] <- est(make_fd("2022", k), label = paste("2022", q22[k]))
d22p <- make_fd("2022", 1:5)
res[["2022_pooled"]] <- est(d22p, label = "2022 pooled (Q1-Q5)")
d20 <- make_fd("2020", 1, base = "2016D")
res[["2020"]] <- est(d20, label = "2020 seat cut (no quorum)")
for (k in 1:5) res[[paste0("2025_", k)]] <- est(make_fd("2025", k), label = paste("2025", q25[k]))
d25p <- make_fd("2025", 1:5)
res[["2025_pooled"]] <- est(d25p, label = "2025 pooled (Q1-Q5), runoffs")
# elector-weighted versions (consistent with national aggregation in the counterfactuals)
resw <- list()
for (k in 1:5) resw[[paste0("2022_", k)]] <- est(make_fd("2022", k), w = "electors", label = paste("2022", q22[k]), R = 200)
resw[["2022_pooled"]] <- est(d22p, w = "electors", label = "2022 pooled (Q1-Q5)", R = 200)
resw[["2020"]] <- est(d20, w = "electors", label = "2020 seat cut (no quorum)", R = 200)
for (k in 1:5) resw[[paste0("2025_", k)]] <- est(make_fd("2025", k), w = "electors", label = paste("2025", q25[k]), R = 200)
ivw <- rbindlist(resw, idcol = "id")
fwrite(ivw, file.path(tabs, "iv_weighted.csv"))
ivres <- rbindlist(res, idcol = "id")
fwrite(ivres, file.path(tabs, "iv_main.csv"))
print(ivres[, .(id, n_treated, pi, F, thetaC, thetaC_se, thetaA, gap, gap_se, bi_share)], digits = 3)

# H2 contrast: quorum (2022 pooled) gap minus no-quorum (2020) gap, joint bootstrap
dd <- merge(d22p[, .(key, prov, conc22 = conc, dT22 = dT, dY22 = dY, dN22 = dN, y22 = yes_pe, v22 = valid_pe)],
            d20[, .(key, conc20 = conc, dT20 = dT, dY20 = dY, dN20 = dN, y20 = yes_pe, v20 = valid_pe)], by = "key")
gapf <- function(x) {
  g <- function(dTn, dYn, dNn, zn, yn, vn) {
    rY <- fast_rho(x[[dYn]], x[[zn]], x$prov); rN <- fast_rho(x[[dNn]], x[[zn]], x$prov)
    tr <- x[[zn]] == 1
    rY / (rY + rN) - (mean(x[[yn]][tr]) - rY) / (mean(x[[vn]][tr]) - rY - rN)
  }
  g22 <- g("dT22", "dY22", "dN22", "conc22", "y22", "v22"); g20 <- g("dT20", "dY20", "dN20", "conc20", "y20", "v20")
  c(g22 = g22, g20 = g20, diff = g22 - g20)
}
h2_point <- gapf(dd)
h2_boot <- t(replicate(B_REPS, gapf(dd[sample(.N, .N, replace = TRUE)])))
h2 <- data.table(stat = names(h2_point), est = h2_point, se = apply(h2_boot, 2, sd),
                 lo = apply(h2_boot, 2, quantile, 0.025), hi = apply(h2_boot, 2, quantile, 0.975))
fwrite(h2, file.path(tabs, "h2_quorum_contrast.csv")); print(h2)

# LaTeX: main IV table
iv_rows <- function(x) sprintf("%s & %d & %s (%s) & %s & %s & %s & %s (%s) & %s & %s (%s) & %s \\\\",
                               x$label, x$n_treated, pct(x$pi), pct(x$pi_se), formatC(x$F, format = "d", big.mark = ","),
                               pct(x$rhoY), pct(x$rhoN), pct(x$thetaC), pct(x$thetaC_se), pct(x$thetaA),
                               pct(x$gap), pct(x$gap_se), pct(x$bi_share))
ivt <- copy(ivres)
ivt[, label := sub("^20[0-9]{2} ", "", label)]
writeLines(c("\\multicolumn{10}{l}{\\cellcolor{paleblue}\\textit{June 2022, abrogative (quorum); baseline April 2016}} \\\\",
             iv_rows(ivt[grepl("^2022", id)]),
             "\\multicolumn{10}{l}{\\cellcolor{paleblue}\\textit{September 2020, constitutional (no quorum); baseline December 2016}} \\\\",
             iv_rows(ivt[id == "2020"]),
             "\\multicolumn{10}{l}{\\cellcolor{paleblue}\\textit{June 2025, abrogative (quorum); concurrency = 13 mayoral runoffs; baseline April 2016}} \\\\",
             iv_rows(ivt[grepl("^2025", id)])),
           file.path(tabs, "tab_iv_main.tex"))

# figure: compliers vs always-takers
fp <- ivres[id %in% c(paste0("2022_", 1:5), "2022_pooled", "2020")]
fp[, lab := factor(label, levels = rev(label))]
fpl <- rbind(fp[, .(lab, type = "Compliers (mobilised by the mayoral election)", est = thetaC,
                    lo = thetaC - 1.96 * thetaC_se, hi = thetaC + 1.96 * thetaC_se)],
             fp[, .(lab, type = "Always-voters (vote without concurrency)", est = thetaA,
                    lo = thetaA - 1.96 * thetaA_se, hi = thetaA + 1.96 * thetaA_se)])
pc <- ggplot(fpl, aes(100 * est, lab, colour = type, shape = type)) +
  geom_vline(xintercept = 50, colour = col_g, linetype = "dashed", linewidth = 0.4) +
  geom_errorbar(aes(xmin = 100 * lo, xmax = 100 * hi), width = 0.2, orientation = "y", position = position_dodge(width = 0.5)) +
  geom_point(size = 2.2, position = position_dodge(width = 0.5)) +
  scale_colour_manual(values = c(col_t, col_c), name = NULL) + scale_shape_manual(values = c(17, 16), name = NULL) +
  labs(x = "YES share of valid votes (%)", y = NULL) + guides(colour = guide_legend(nrow = 2))
ggsave(file.path(figs, "fig_complier_shares.pdf"), pc, width = 6.4, height = 3.6)

# =====================================================================
# 5. Robustness (2022 pooled across the five questions)
# =====================================================================
R2 <- 200
rob <- list()
rob[["Main specification"]] <- res[["2022_pooled"]]
rob[["Clustered by province"]] <- est(d22p, cl = "prov", R = R2)
rob[["Weighted by electors"]] <- est(d22p, w = "electors", R = R2)
rob[["Baseline = mean of Apr 2016 and Jun 2025"]] <- est(make_fd("2022", 1:5, base = c("2016A", "2025")), R = R2)
rob[["Baseline = mean of Jun 2011 and Apr 2016"]] <- est(make_fd("2022", 1:5, base = c("2011", "2016A"))[!is.na(dT)], R = R2)
rob[["No province FE"]] <- est(d22p, fe = NULL, R = R2)
rob[["Region FE instead of province FE"]] <- est(d22p, fe = "reg", R = R2)
rob[["Province x size-class FE"]] <- est(d22p[, pxs := paste(prov, sizebin)], fe = "pxs", R = R2)
rob[["Drop off-cycle and dissolved councils"]] <- est(d22p[(conc == 1 & v2017 == 1) | (conc == 0 & v2017 == 0)], R = R2)
rob[["Instrument = voted in June 2017 (cycle)"]] <- est(d22p, z = "v2017", R = R2)
rob[["Stable electorate (no mergers)"]] <- est(d22p[stable_size == 1], R = R2)
rob[["Electorate < 15,000 (single-round races)"]] <- est(d22p[e22 < 15000], R = R2)
robt <- rbindlist(rob, idcol = "spec")
fwrite(robt, file.path(tabs, "robustness_2022.csv"))
writeLines(robt[, sprintf("%s & %s & %s (%s) & %s & %s (%s) & %s & %s (%s) \\\\", spec,
                          format(n, big.mark = ","), pct(pi), pct(pi_se), formatC(F, format = "d", big.mark = ","),
                          pct(thetaC), pct(thetaC_se), pct(thetaA), pct(gap), pct(gap_se))],
           file.path(tabs, "tab_robust.tex"))

# Levels with lagged-outcome controls (no differencing)
lv <- merge(get_out("2022", 1:5)[, .(key, turnout, yes_pe, no_pe, valid_pe, conc)], pre, by = "key")
lv_fs <- feols(turnout ~ conc + t16a + t16d + y16a + y16d + loge + sh18_m5s + sh18_lega + sh18_pd + sh18_fi | prov,
               lv, vcov = "hetero")
lv_iv <- feols(yes_pe ~ t16a + t16d + y16a + y16d + loge + sh18_m5s + sh18_lega + sh18_pd + sh18_fi | prov |
                 valid_pe ~ conc, lv, vcov = "hetero")
lvl <- data.table(spec = "Levels, lagged outcomes and 2018 vote as controls", n = nobs(lv_fs),
                  pi = coef(lv_fs)["conc"], pi_se = se(lv_fs)["conc"],
                  thetaC = coef(lv_iv)["fit_valid_pe"], thetaC_se = se(lv_iv)["fit_valid_pe"])
fwrite(lvl, file.path(tabs, "robustness_levels.csv")); print(lvl)

# Pooled all-referendum TWFE (municipality FE + province x referendum FE)
tw <- B[ref_id %in% c("2016A", "2016D", "2020", "2022", "2025", "2026"),
        .(turnout = mean(turnout), yes_pe = mean(yes_pe), valid_pe = mean(valid_pe),
          conc = max(concurrent)), by = .(key, ref_id)]
tw <- merge(tw, attr[, .(key, prov)], by = "key")
tw[, `:=`(c22 = as.integer(ref_id == "2022") * conc, c20 = as.integer(ref_id == "2020") * conc,
          c25 = as.integer(ref_id == "2025") * conc)]
tw_fs <- feols(turnout ~ c22 + c20 + c25 | key + prov^ref_id, tw, cluster = ~key)
tw_y  <- feols(yes_pe ~ c22 + c20 + c25 | key + prov^ref_id, tw, cluster = ~key)
tw_v  <- feols(valid_pe ~ c22 + c20 + c25 | key + prov^ref_id, tw, cluster = ~key)
twfe <- data.table(term = c("c22", "c20", "c25"), pi = coef(tw_fs)[c("c22", "c20", "c25")],
                   pi_se = se(tw_fs)[c("c22", "c20", "c25")],
                   thetaC = coef(tw_y)[c("c22", "c20", "c25")] / coef(tw_v)[c("c22", "c20", "c25")])
fwrite(twfe, file.path(tabs, "robustness_twfe_all_refs.csv")); print(twfe)

# =====================================================================
# 6. Heterogeneity (2022 pooled)
# =====================================================================
het <- list()
for (s in levels(attr$sizebin)) het[[paste("Electors", s)]] <- est(d22p[sizebin == s], R = 150)
for (m in c("North", "Centre", "South")) het[[m]] <- est(d22p[macro == m], R = 150)
d22p[, right_t := cut(sh18_right, quantile(sh18_right, c(0, 1/3, 2/3, 1), na.rm = TRUE),
                      labels = c("Right 2018: low tercile", "Right 2018: middle", "Right 2018: high tercile"),
                      include.lowest = TRUE)]
for (r in levels(d22p$right_t)) het[[r]] <- est(d22p[right_t == r], R = 150)
# race characteristics exist only for treated municipalities: compare each type
# of treated municipality with all controls (province + size-class FE)
d22p[, pxs := paste(prov, sizebin)]
d22p[, race := fifelse(conc == 0, "control",
                       fifelse(n_cand == 1, "uncontested",
                               fifelse(margin < 0.2, "close", "lopsided")))]
for (r in c("uncontested", "close", "lopsided")) {
  lab <- c(uncontested = "Mayoral race uncontested (1 candidate)", close = "Contested, margin < 20 pp",
           lopsided = "Contested, margin >= 20 pp")[r]
  het[[lab]] <- est(d22p[race %in% c("control", r)], fe = "pxs", R = 150)
}
hett <- rbindlist(het, idcol = "group")
fwrite(hett, file.path(tabs, "heterogeneity_2022.csv"))
writeLines(hett[, sprintf("%s & %d & %s (%s) & %s (%s) & %s & %s (%s) \\\\", group, n_treated,
                          pct(pi), pct(pi_se), pct(thetaC), pct(thetaC_se), pct(thetaA), pct(gap), pct(gap_se))],
           file.path(tabs, "tab_heterogeneity.tex"))
hp <- hett[, .(group = factor(group, levels = rev(group)), pi, pi_se, thetaC, thetaC_se, gap, gap_se)]
ph1 <- ggplot(hp, aes(100 * pi, group)) +
  geom_errorbar(aes(xmin = 100 * (pi - 1.96 * pi_se), xmax = 100 * (pi + 1.96 * pi_se)), width = 0.25, orientation = "y", colour = col_t) +
  geom_point(colour = col_t, size = 2) + labs(x = "First stage: turnout effect (pp)", y = NULL, title = "A. First stage")
ph2 <- ggplot(hp, aes(100 * gap, group)) +
  geom_vline(xintercept = 0, colour = col_g, linewidth = 0.4) +
  geom_errorbar(aes(xmin = 100 * (gap - 1.96 * gap_se), xmax = 100 * (gap + 1.96 * gap_se)), width = 0.25, orientation = "y", colour = col_c) +
  geom_point(colour = col_c, size = 2, shape = 17) +
  labs(x = "Gap: compliers minus always-voters (pp)", y = NULL, title = "B. Preference gap") +
  theme(axis.text.y = element_blank())
ggsave(file.path(figs, "fig_heterogeneity.pdf"), ph1 + ph2, width = 7.4, height = 4.2)

# =====================================================================
# 7. Counterfactuals
# =====================================================================
# national totals including special-statute regions and voters abroad
nat22 <- as.data.table(read_excel(file.path(ext, "referendum-20220612/12062022_ReferendumItaliaPiEstero_Scrutini.xlsx")))
nat22 <- nat22[, .(q = as.integer(NUMREFERENDUM), E = as.numeric(ELETTORITOTALI), V = as.numeric(NUMVOTANTITOTALI),
                   Y = as.numeric(VOTIVALIDISI), N = as.numeric(VOTIVALIDINO))]
est25 <- as.data.table(read_excel(file.path(ext, "referendum-20250608/OPENDATA_livEsteroNazione.xlsx")))
est25 <- est25[, .(Ea = sum(as.numeric(ELETTORITOT)), Va = sum(as.numeric(VOTANTITOT)),
                   Ya = sum(as.numeric(VOTIVALIDI_SI)), Na = sum(as.numeric(VOTIVALIDI) - as.numeric(VOTIVALIDI_SI))),
               by = .(q = as.integer(NUMQUESITO))]
rl <- fread(file.path(proc, "referendum_long.csv.gz"))
it <- rl[ref_id %in% c("2022", "2025"), .(E = sum(electors), V = sum(voters), Y = sum(yes), N = sum(no)), by = .(ref_id, q)]
nat <- rbind(nat22[, .(ref_id = "2022", q, E, V, Y, N)],
             merge(it[ref_id == "2025"], est25, by = "q")[, .(ref_id, q, E = E + Ea, V = V + Va, Y = Y + Ya, N = N + Na)])
nat <- merge(nat, it, by = c("ref_id", "q"), suffixes = c("", "_italy"))
nat[, `:=`(turnout = V / E, yes_share = Y / (Y + N), abroad_E = E - E_italy)]
fwrite(nat, file.path(tabs, "national_totals.csv")); print(nat)

# (a) universal concurrency, 2022: bin-specific effects applied to every
#     non-concurrent ordinary-statute municipality; special-statute regions and
#     voters abroad unchanged (scenario A) or given the same uplift (scenario B)
ordin <- unique(pan$reg)
all22 <- rl[ref_id == "2022"]
all22[, reg := sub("\\|.*$", "", key)]
all22 <- merge(all22, unique(pan[ref_id == "2022", .(key, conc = concurrent)]), by = "key", all.x = TRUE)
all22[is.na(conc), conc := 0L]
all22[, ordinary := reg %in% ordin]
all22[, sizebin := cut(electors, c(0, 1000, 3000, 10000, 30000, Inf),
                       labels = c("<1k", "1-3k", "3-10k", "10-30k", ">30k"), right = FALSE)]
univ <- function(dq, qq, special_uplift = FALSE) {
  eff <- dq[, as.list(derived(.SD)[c("pi", "rhoY", "rhoN")]), by = sizebin]
  a <- merge(all22[q == qq], eff, by = "sizebin")
  up <- a$conc == 0 & (a$ordinary | special_uplift)
  a[, `:=`(V2 = voters + up * pmin(pi * electors, electors - voters),
           Y2 = yes + up * rhoY * electors, N2 = no + up * rhoN * electors)]
  n <- nat[ref_id == "2022" & q == qq]
  abroad <- n[, .(E = E - E_italy, V = V - V_italy, Y = Y - Y_italy, N = N - N_italy)]
  c(turnout = (sum(a$V2) + abroad$V) / (sum(a$electors) + abroad$E),
    yes_share = (sum(a$Y2) + abroad$Y) / (sum(a$Y2) + sum(a$N2) + abroad$Y + abroad$N))
}
cfu <- rbindlist(lapply(1:5, function(k) {
  dq <- make_fd("2022", k)
  out <- list()
  for (sc in c(FALSE, TRUE)) {
    pt <- univ(dq, k, sc)
    bt <- t(replicate(150, univ(dq[sample(.N, .N, replace = TRUE)], k, sc)))
    out[[length(out) + 1]] <- data.table(q = k, scenario = ifelse(sc, "B: also special-statute regions", "A: ordinary-statute regions"),
                                         turnout = pt["turnout"], turnout_lo = quantile(bt[, 1], 0.025), turnout_hi = quantile(bt[, 1], 0.975),
                                         yes_share = pt["yes_share"], yes_lo = quantile(bt[, 2], 0.025), yes_hi = quantile(bt[, 2], 0.975),
                                         p_quorum = mean(bt[, 1] > 0.5), p_yes = mean(bt[, 2] > 0.5))
  }
  rbindlist(out)
}))
fwrite(cfu, file.path(tabs, "counterfactual_universal_concurrency_2022.csv")); print(cfu)

# (b) full turnout: breakdown value s* = YES share among the remaining abstainers'
#     valid votes at which YES and NO tie; abstainers cast valid votes at the
#     compliers' rate (2022 question-specific; 2022 pooled rate for 2025)
bk <- copy(nat)
bk[, cid := paste(ref_id, q, sep = "_")]
vr_w <- setNames(ivw$valid_rate, ivw$id); th_w <- setNames(ivw$thetaC, ivw$id)
th_w_se <- setNames(ivw$thetaC_se, ivw$id); th_u <- setNames(ivres$thetaC, ivres$id)
bk[, r := unname(vr_w[cid])]
bk[ref_id == "2025", r := unname(vr_w["2022_pooled"])]
bk[, A := E - V]
bk[, s_star := (0.5 * (Y + N + r * A) - Y) / (r * A)]
bk[, s_star_r1 := (0.5 * (Y + N + A) - Y) / A]
bk[, thetaC := unname(th_w[cid])]            # elector-weighted complier share (main)
bk[, thetaC_se := unname(th_w_se[cid])]
bk[, thetaC_unw := unname(th_u[cid])]        # unweighted (municipality average)
bk[, full_yes_if_like_compliers := (Y + thetaC * r * A) / (Y + N + r * A)]
bk[, full_yes_unw := (Y + thetaC_unw * r * A) / (Y + N + r * A)]
bk[, label := fifelse(ref_id == "2022", q22[q], q25[q])]
fwrite(bk, file.path(tabs, "counterfactual_full_turnout.csv")); print(bk[, .(ref_id, q, turnout, yes_share, r, s_star, s_star_r1, thetaC, full_yes_if_like_compliers)])
writeLines(sapply(seq_len(nrow(bk)), function(i) {
  b <- bk[i]
  u <- if (b$ref_id == "2022") cfu[q == b$q & grepl("^A", scenario)] else NULL
  sprintf("%s & %s & %s & %s & %s & %s (%s) & %s \\\\", paste(b$ref_id, b$label), pct(b$turnout), pct(b$yes_share),
          if (is.null(u)) "--" else paste0(pct(u$turnout), " / ", pct(u$yes_share)),
          pct(b$s_star), pct(b$thetaC), pct(b$thetaC_se), pct(b$full_yes_if_like_compliers))
}), file.path(tabs, "tab_counterfactual.tex"))

pcf <- bk[, .(lab = factor(paste(ref_id, label), levels = rev(paste(ref_id, label))),
              voters = yes_share, s_star, thetaC, lo = thetaC - 1.96 * thetaC_se, hi = thetaC + 1.96 * thetaC_se)]
pcf[, lo := pmax(lo, 0)][, hi := pmin(hi, 1)]
pk <- ggplot(pcf, aes(y = lab)) +
  geom_segment(aes(x = 100 * s_star, xend = 100, yend = lab), colour = "grey85", linewidth = 3) +
  geom_errorbar(aes(xmin = 100 * lo, xmax = 100 * hi), width = 0.25, orientation = "y", colour = col_t) +
  geom_point(aes(x = 100 * thetaC, shape = "Compliers (IV estimate, 95% CI)"), colour = col_t, size = 2.2) +
  geom_point(aes(x = 100 * voters, shape = "Actual voters (national)"), colour = col_c, size = 2.2) +
  geom_point(aes(x = 100 * s_star, shape = "Breakdown value s*"), colour = "black", size = 2.4) +
  scale_shape_manual(values = c("Compliers (IV estimate, 95% CI)" = 17, "Actual voters (national)" = 16,
                                "Breakdown value s*" = 124), name = NULL) +
  labs(x = "YES share of valid votes (%)", y = NULL,
       caption = "Grey band: abstainer YES shares for which YES would still have won under full turnout.") +
  coord_cartesian(xlim = c(0, 100))
ggsave(file.path(figs, "fig_counterfactual.pdf"), pk, width = 7.0, height = 4.0)

cat("\nAll analysis outputs written.\n")
