# =====================================================================
#  05_bayesian.R -- Bayesian prototype: hierarchical Wald estimator with
#  partial pooling of complier preferences across provinces
#
#  Run from scripts/ after 02 and 03:   Rscript 05_bayesian.R
#
#  Model (2022 referendum, one model per question and one pooled):
#   Stage 1 (data): within each province p, regress the municipality-level
#     first differences (turnout, YES per elector, NO per elector; June 2022
#     minus April 2016) on the concurrency dummy -> b_hat_p = (pi, rhoY, rhoN)_p
#     with sampling covariance S_p = Sigma_res,p * (1/n1 + 1/n0).
#   Stage 2 (hierarchy):  b_hat_p ~ N(b_p, S_p),  b_p ~ N(mu, Sigma),
#     mu ~ N(0, 10^2 I) (vague), Sigma ~ Inv-Wishart(nu0 = 5, Psi0 = s0^2 I).
#   Complier YES share in province p: theta_p = rhoY_p / (rhoY_p + rhoN_p).
#   Sampler: hand-written Gibbs sampler (all full conditionals are conjugate;
#   4 chains x 3,500 iterations, 500 burn-in);
#   validated against the same model written in Stan (cmdstanr, NUTS/HMC).
#  Output: output/tables/bayes_*.csv, tab_bayes.tex; output/figures/fig_bayes_*.pdf
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(ggplot2)
  library(readxl)
})
set.seed(20261104)
root <- normalizePath("..")
proc <- file.path(root, "data", "processed")
ext  <- file.path(root, "data", "raw", "eligendo", "extracted")
figs <- file.path(root, "output", "figures")
tabs <- file.path(root, "output", "tables")
theme_set(theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank(), legend.position = "bottom"))

pan <- fread(file.path(proc, "panel.csv.gz"))[balanced == 1]
pan[, prov := sub("^[^|]*\\|([^|]*)\\|.*$", "\\1", key)]

fd <- function(qq) {
  t <- pan[ref_id == "2022" & q %in% qq, .(T1 = mean(turnout), Y1 = mean(yes_pe), N1 = mean(no_pe),
                                           E = mean(electors), V = mean(voters), z = max(concurrent)), by = .(key, prov)]
  b <- pan[ref_id == "2016A", .(T0 = turnout, Y0 = yes_pe, N0 = no_pe), by = key]
  d <- merge(t, b, by = "key")
  d[, `:=`(dT = T1 - T0, dY = Y1 - Y0, dN = N1 - N0)]
  d
}

# ---------------------------------------------------------------------
# Stage 1: province-level estimates and sampling covariances
# ---------------------------------------------------------------------
# weighted = TRUE: elector-weighted means within province (Kish effective sample
# sizes in the sampling covariance), so that the province estimates aggregate to
# electors, as needed for the national counterfactual
stage1 <- function(d, weighted = FALSE) {
  d[, {
    n1 <- sum(z); n0 <- sum(1 - z)
    if (n1 >= 1 && n0 >= 2) {
      Ymat <- as.matrix(.SD[, .(dT, dY, dN)])
      w <- if (weighted) E else rep(1, .N)
      wm <- function(g) colSums(Ymat[z == g, , drop = FALSE] * w[z == g]) / sum(w[z == g])
      b <- wm(1) - wm(0)
      res <- Ymat
      res[z == 1, ] <- sweep(Ymat[z == 1, , drop = FALSE], 2, wm(1))
      res[z == 0, ] <- sweep(Ymat[z == 0, , drop = FALSE], 2, wm(0))
      neff <- function(g) sum(w[z == g])^2 / sum(w[z == g]^2)
      Sres <- if (weighted) crossprod(res * sqrt(w)) / sum(w) * (n1 + n0) / max(n1 + n0 - 2, 1) else
        crossprod(res) / max(n1 + n0 - 2, 1)
      S <- Sres * (1 / neff(1) + 1 / neff(0))
      list(n1 = n1, n0 = n0, bT = b[1], bY = b[2], bN = b[3],
           S11 = S[1, 1], S12 = S[1, 2], S13 = S[1, 3], S22 = S[2, 2], S23 = S[2, 3], S33 = S[3, 3])
    } else list(n1 = n1, n0 = n0, bT = NA_real_, bY = NA_real_, bN = NA_real_,
                S11 = NA_real_, S12 = NA_real_, S13 = NA_real_, S22 = NA_real_, S23 = NA_real_, S33 = NA_real_)
  }, by = prov]
}
Smat <- function(r) matrix(c(r$S11, r$S12, r$S13, r$S12, r$S22, r$S23, r$S13, r$S23, r$S33), 3, 3)

rinvwish <- function(nu, Psi) { W <- rWishart(1, nu, solve(Psi))[, , 1]; solve(W) }
rmvn <- function(m, S) as.vector(m + t(chol(S)) %*% rnorm(length(m)))

gibbs <- function(s1, iters = 3500, burn = 500, chains = 4, s0 = 0.05, nu0 = 5) {
  P <- nrow(s1); dK <- 3
  bh <- as.matrix(s1[, .(bT, bY, bN)])
  Sinv <- lapply(seq_len(P), function(p) solve(Smat(s1[p])))
  Psi0 <- diag(s0^2, dK)
  out <- vector("list", chains)
  for (ch in seq_len(chains)) {
    mu <- colMeans(bh) + rnorm(3, 0, 0.02); Sig <- diag(0.05^2, 3)
    keep_mu <- matrix(NA, iters - burn, 3); keep_b <- array(NA, c(iters - burn, P, 3))
    keep_Sig <- array(NA, c(iters - burn, 3, 3))
    b <- bh
    for (it in seq_len(iters)) {
      SigInv <- solve(Sig)
      for (p in seq_len(P)) {
        V <- solve(Sinv[[p]] + SigInv)
        m <- V %*% (Sinv[[p]] %*% bh[p, ] + SigInv %*% mu)
        b[p, ] <- rmvn(m, (V + t(V)) / 2)
      }
      Vmu <- solve(P * SigInv + diag(1 / 100, 3))
      mu <- rmvn(Vmu %*% (SigInv %*% colSums(b)), (Vmu + t(Vmu)) / 2)
      dev <- sweep(b, 2, mu)
      Sig <- rinvwish(nu0 + P, Psi0 + crossprod(dev))
      if (it > burn) { keep_mu[it - burn, ] <- mu; keep_b[it - burn, , ] <- b; keep_Sig[it - burn, , ] <- Sig }
    }
    out[[ch]] <- list(mu = keep_mu, b = keep_b, Sig = keep_Sig)
  }
  out
}
rhat <- function(x) {   # x: iterations x chains
  n <- nrow(x); m <- ncol(x)
  B <- n * var(colMeans(x)); W <- mean(apply(x, 2, var))
  sqrt(((n - 1) / n * W + B / n) / W)
}

# national totals for the full-turnout counterfactual (Italy + abroad)
nat22 <- as.data.table(read_excel(file.path(ext, "referendum-20220612/12062022_ReferendumItaliaPiEstero_Scrutini.xlsx")))
nat22 <- nat22[, .(q = as.integer(NUMREFERENDUM), E = as.numeric(ELETTORITOTALI), V = as.numeric(NUMVOTANTITOTALI),
                   Y = as.numeric(VOTIVALIDISI), N = as.numeric(VOTIVALIDINO))]
rl <- fread(file.path(proc, "referendum_long.csv.gz"))[ref_id == "2022"]
rl[, prov := sub("^[^|]*\\|([^|]*)\\|.*$", "\\1", key)]

run_question <- function(qq, label, s0 = 0.05, iters = 3500, weighted = FALSE) {
  d <- fd(qq); s1 <- stage1(d, weighted)
  est <- s1[!is.na(bT) & n1 >= 2]          # provinces with at least two treated municipalities
  draws <- gibbs(est, iters = iters, s0 = s0)
  mu <- do.call(rbind, lapply(draws, `[[`, "mu"))
  bl <- lapply(draws, `[[`, "b")            # stack chains along the iteration dimension
  bpost <- array(NA_real_, c(sum(sapply(bl, function(a) dim(a)[1])), dim(bl[[1]])[2], 3))
  pos <- 0
  for (a in bl) { n <- dim(a)[1]; bpost[(pos + 1):(pos + n), , ] <- a; pos <- pos + n }
  theta_nat <- mu[, 2] / (mu[, 2] + mu[, 3])
  rh <- c(pi = rhat(sapply(draws, function(z) z$mu[, 1])),
          theta = rhat(sapply(draws, function(z) z$mu[, 2] / (z$mu[, 2] + z$mu[, 3]))))
  theta_p <- bpost[, , 2] / (bpost[, , 2] + bpost[, , 3])
  # full turnout counterfactual: abstainers in estimated provinces vote like that
  # province's compliers; abstainers elsewhere (other provinces, special-statute
  # regions, abroad) like the national complier average (mu)
  qn <- if (length(qq) == 1) qq else 1:5
  tot <- rl[q %in% qn, .(E = sum(electors), V = sum(voters), Y = sum(yes), N = sum(no)), by = .(prov, q)]
  tot <- tot[, .(E = mean(E), V = mean(V), Y = mean(Y), N = mean(N)), by = prov]   # mean across questions if pooled
  n22 <- nat22[q %in% qn, .(E = mean(E), V = mean(V), Y = mean(Y), N = mean(N))]
  abroad <- n22 - tot[, .(E = sum(E), V = sum(V), Y = sum(Y), N = sum(N))]
  idx <- match(tot$prov, est$prov)
  A_p <- tot$E - tot$V
  full <- sapply(seq_len(nrow(mu)), function(s) {
    yr <- ifelse(is.na(idx), mu[s, 2] / mu[s, 1], bpost[s, idx, 2] / bpost[s, idx, 1])
    nr <- ifelse(is.na(idx), mu[s, 3] / mu[s, 1], bpost[s, idx, 3] / bpost[s, idx, 1])
    yr <- pmin(pmax(yr, 0), 1); nr <- pmin(pmax(nr, 0), 1)
    Yf <- sum(tot$Y + A_p * yr) + abroad$Y + (abroad$E - abroad$V) * mu[s, 2] / mu[s, 1]
    Nf <- sum(tot$N + A_p * nr) + abroad$N + (abroad$E - abroad$V) * mu[s, 3] / mu[s, 1]
    Yf / (Yf + Nf)
  })
  list(label = label, est = est, mu = mu, theta_nat = theta_nat, theta_p = theta_p, full = full, rhat = rh,
       n_prov = nrow(est), n_prov_all = nrow(s1))
}

q22 <- c("Q1 Severino law", "Q2 Pre-trial detention", "Q3 Separation of careers",
         "Q4 Judicial councils", "Q5 CSM candidacies")
runs <- list()
runs[["pooled"]] <- run_question(1:5, "Pooled (Q1-Q5), unweighted")
runs[["w_pooled"]] <- run_question(1:5, "Pooled (Q1-Q5)", weighted = TRUE)
for (k in 1:5) runs[[paste0("w_q", k)]] <- run_question(k, q22[k], weighted = TRUE)

summ <- rbindlist(lapply(runs, function(r) data.table(
  question = r$label, provinces = r$n_prov, provinces_total = r$n_prov_all,
  pi_mean = mean(r$mu[, 1]), pi_lo = quantile(r$mu[, 1], 0.025), pi_hi = quantile(r$mu[, 1], 0.975),
  theta_mean = mean(r$theta_nat), theta_lo = quantile(r$theta_nat, 0.025), theta_hi = quantile(r$theta_nat, 0.975),
  full_mean = mean(r$full), full_lo = quantile(r$full, 0.025), full_hi = quantile(r$full, 0.975),
  p_yes_full = mean(r$full > 0.5), rhat_pi = r$rhat["pi"], rhat_theta = r$rhat["theta"])))
fwrite(summ, file.path(tabs, "bayes_summary.csv")); print(summ, digits = 3)
pc <- function(x) formatC(100 * x, format = "f", digits = 1)
writeLines(summ[, sprintf("%s & %d / %d & %s [%s, %s] & %s [%s, %s] & %s [%s, %s] & %s \\\\", question, provinces, provinces_total,
                          pc(pi_mean), pc(pi_lo), pc(pi_hi), pc(theta_mean), pc(theta_lo), pc(theta_hi),
                          pc(full_mean), pc(full_lo), pc(full_hi), formatC(p_yes_full, format = "f", digits = 3))],
           file.path(tabs, "tab_bayes.tex"))

# prior sensitivity: scale of the inverse-Wishart prior, for the closest call
# (Q1, elector-weighted)
sens <- rbindlist(lapply(c(0.02, 0.05, 0.15), function(s0) {
  r <- if (s0 == 0.05) runs[["w_q1"]] else run_question(1, q22[1], s0 = s0, iters = 2500, weighted = TRUE)
  data.table(s0 = s0, theta_mean = mean(r$theta_nat), theta_lo = quantile(r$theta_nat, 0.025),
             theta_hi = quantile(r$theta_nat, 0.975), sd_theta_p = mean(apply(r$theta_p, 1, sd)),
             full_mean = mean(r$full), p_yes_full = mean(r$full > 0.5))
}))
fwrite(sens, file.path(tabs, "bayes_prior_sensitivity.csv")); print(sens)

# ---------------------------------------------------------------------
# Validation: the same hierarchical model in Stan (NUTS), pooled outcome
# ---------------------------------------------------------------------
stan_ok <- FALSE
stan_res <- tryCatch({
  suppressPackageStartupMessages(library(cmdstanr))
  code <- "
data {
  int<lower=1> P;
  array[P] vector[3] bhat;
  array[P] matrix[3, 3] S;
  real<lower=0> s0;
}
parameters {
  vector[3] mu;
  cholesky_factor_corr[3] Lc;
  vector<lower=0>[3] tau;
  array[P] vector[3] z;
}
transformed parameters {
  array[P] vector[3] b;
  for (p in 1:P) b[p] = mu + diag_pre_multiply(tau, Lc) * z[p];
}
model {
  mu ~ normal(0, 10);
  tau ~ normal(0, 2 * s0);
  Lc ~ lkj_corr_cholesky(2);
  for (p in 1:P) {
    z[p] ~ std_normal();
    bhat[p] ~ multi_normal(b[p], S[p]);
  }
}
generated quantities {
  real theta = mu[2] / (mu[2] + mu[3]);
}"
  f <- write_stan_file(code, dir = tempdir())
  mod <- cmdstan_model(f, quiet = TRUE)
  est <- runs[["pooled"]]$est
  sd <- list(P = nrow(est), bhat = lapply(seq_len(nrow(est)), function(p) as.numeric(est[p, .(bT, bY, bN)])),
             S = lapply(seq_len(nrow(est)), function(p) Smat(est[p])), s0 = 0.05)
  fit <- mod$sample(data = sd, chains = 4, parallel_chains = 4, iter_warmup = 1000, iter_sampling = 1000,
                    refresh = 0, seed = 20261104, adapt_delta = 0.95, show_messages = FALSE, show_exceptions = FALSE)
  s <- fit$summary(c("mu", "theta"))
  dg <- fit$diagnostic_summary(quiet = TRUE)
  stan_ok <- TRUE
  list(summary = as.data.table(s), divergences = sum(dg$num_divergent))
}, error = function(e) { message("Stan validation failed: ", conditionMessage(e)); NULL })
if (!is.null(stan_res)) {
  cmpr <- data.table(quantity = c("mu_pi", "mu_rhoY", "mu_rhoN", "theta"),
                     gibbs_mean = c(colMeans(runs[["pooled"]]$mu), mean(runs[["pooled"]]$theta_nat)),
                     stan_mean = stan_res$summary$mean, stan_q5 = stan_res$summary$q5, stan_q95 = stan_res$summary$q95,
                     stan_rhat = stan_res$summary$rhat, stan_ess_bulk = stan_res$summary$ess_bulk,
                     stan_divergences = stan_res$divergences)
  fwrite(cmpr, file.path(tabs, "bayes_gibbs_vs_stan.csv")); print(cmpr)
}

# ---------------------------------------------------------------------
# Figures: shrinkage of province complier shares; posterior of full-turnout YES
# ---------------------------------------------------------------------
r <- runs[["pooled"]]
sh <- data.table(prov = r$est$prov, n1 = r$est$n1,
                 raw = r$est$bY / (r$est$bY + r$est$bN),
                 post = colMeans(r$theta_p), lo = apply(r$theta_p, 2, quantile, 0.05),
                 hi = apply(r$theta_p, 2, quantile, 0.95))
setorder(sh, post); sh[, rank := .I]
fwrite(sh, file.path(tabs, "bayes_province_thetas.csv"))
ps <- ggplot(sh, aes(y = rank)) +
  geom_vline(xintercept = 100 * mean(r$theta_nat), colour = "#5A6270", linetype = "dashed") +
  geom_errorbar(aes(xmin = 100 * lo, xmax = 100 * hi), width = 0, orientation = "y", colour = "#0046AD", alpha = 0.5) +
  geom_point(aes(x = 100 * pmin(pmax(raw, 0), 1), shape = "Province Wald ratio (no pooling)"), colour = "#C46A00", size = 1.4) +
  geom_point(aes(x = 100 * post, shape = "Posterior mean (partial pooling), 90% interval"), colour = "#0046AD", size = 1.6) +
  scale_shape_manual(values = c(16, 4), name = NULL) +
  labs(x = "Complier YES share of valid votes, 2022 (pooled questions, %)", y = "Provinces (sorted)") +
  theme(axis.text.y = element_blank()) + guides(shape = guide_legend(nrow = 2))
ggsave(file.path(figs, "fig_bayes_shrinkage.pdf"), ps, width = 5.6, height = 4.4)

fl <- rbindlist(lapply(runs[paste0("w_q", 1:5)], function(r) data.table(question = r$label, full = r$full)))
pf <- ggplot(fl, aes(100 * full, fill = question)) + geom_density(alpha = 0.5, colour = NA) +
  geom_vline(xintercept = 50, linetype = "dashed", colour = "#5A6270") +
  scale_fill_manual(values = c("#0046AD", "#C46A00", "#1E7B4F", "#B03A2E", "#5A6270"), name = NULL) +
  labs(x = "YES share under full turnout (%), abstainers voting like their province's compliers", y = "Posterior density") +
  guides(fill = guide_legend(nrow = 2))
ggsave(file.path(figs, "fig_bayes_full_turnout.pdf"), pf, width = 6.8, height = 3.2)
cat("Bayesian prototype done.\n")
