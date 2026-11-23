# =====================================================================
#  helpers/bayes.R -- the Bayesian model used by 06_bounds_bayes.R
#
#  Load with:  source("helpers/bayes.R")   (from scripts/)
#
#  WHAT THE MODEL IS FOR, IN PLAIN WORDS
#  In June 2022 a mayoral election brought extra people to the polling station
#  in 744 municipalities of our main sample. In each of them we can measure
#  four things the mayoral election added, all per elector:
#    iT     extra referendum voters (the compliers)
#    iY     extra YES votes
#    iN     extra NO votes
#    delta  mayoral voters minus referendum voters per elector (the decliners:
#           a net shortfall, read as people who refused the referendum ballot)
#  To ask what would have happened if EVERY Italian municipality had elected
#  its mayor that day, we must predict these four quantities for the
#  municipalities that did not. The model predicts them from:
#    - the municipality's area (North, Centre, South) and size (five classes);
#    - its turnout at its own last mayoral election, and its habitual
#      referendum turnout, the average of the June 2011 and December 2016
#      referendums (places where people vote a lot for mayor, and little in
#      referendums, gain the most);
#    - its province. Provinces with many concurrent municipalities get an
#      estimate close to their own data; provinces with few borrow strength
#      from the others ("partial pooling"); provinces with none are drawn from
#      the spread seen across provinces.
#  Every prediction comes with its uncertainty, so we can say how likely it is
#  that the quorum would have been met and that YES would have won.
#
#  THE MODEL, FORMALLY (for the supplement)
#    y_i = B' x_i + u_p(i) + e_i              i = concurrent municipality
#    y_i   the four effects above (a vector of 4)
#    x_i   area x size indicators, own last mayoral turnout, referendum
#          turnout (2011 and December 2016 average)
#    u_p ~ N(0, Sigma)                        province effects
#    e_i ~ N(0, Omega_s(i))                   municipality noise, one covariance
#                                             matrix per size class (small
#                                             municipalities are noisier)
#    Priors: vec(B) ~ N(0, 10^2 I)            (vague)
#            Sigma   ~ inverse-Wishart(nu0, s0^2 I)
#            Omega_s ~ inverse-Wishart(nu0, psi^2 I)
#
#  HOW IT IS COMPUTED
#  With these choices every block of unknowns has a known distribution once
#  the others are fixed. A Gibbs sampler draws each block in turn, thousands
#  of times; after a warm-up the draws behave like draws from the posterior.
#  We run four independent chains and check that they agree (R-hat close to
#  1). The same model written in Stan (scripts/stan/effects_model.stan), which
#  uses a completely different algorithm, checks that the sampler is right.
#  With provinces = FALSE the same sampler fits the model without province
#  effects (u_p = 0), to see what the partial pooling adds.
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(posterior)    # convergence checks (R-hat, effective sample size)
})

# ---------------------------------------------------------------------
# Random draws from the two distributions the sampler needs (the same two
# functions as in the preliminary analysis)
#   rmvn()      multivariate normal with mean m and covariance S
#   rinvwish()  inverse-Wishart: a random covariance matrix
# ---------------------------------------------------------------------
rmvn <- function(m, S) as.vector(m + t(chol(S)) %*% rnorm(length(m)))
rinvwish <- function(nu, Psi) { W <- rWishart(1, nu, solve(Psi))[, , 1]; solve(W) }
sym <- function(A) (A + t(A)) / 2      # removes rounding asymmetries

# ---------------------------------------------------------------------
# gibbs_effects(): the Gibbs sampler
#   Y     n x D matrix: the effects in each concurrent municipality
#   X     n x K matrix: the predictors
#   prov  province of each municipality (factor)
#   size  size class of each municipality (factor)
#   s0    prior scale of differences between provinces (0.05 = 5 points)
#   psi   prior scale of municipality noise
#   nu0   prior degrees of freedom; D + 2 is the weakest prior with a mean
#   iters, burn, thin, chains: length of each chain, warm-up discarded,
#         keep one draw every `thin`, number of chains
#   provinces  FALSE drops the province effects: the check of what they add
# Returns, for each chain, the kept draws of B, U (province effects), Om
# (noise covariances) and Sig (spread of province effects).
# ---------------------------------------------------------------------
gibbs_effects <- function(Y, X, prov, size, s0 = 0.05, psi = 0.05, nu0 = ncol(Y) + 2,
                          iters = 1250, burn = 250, thin = 2, chains = 4, provinces = TRUE) {
  n <- nrow(Y); D <- ncol(Y); K <- ncol(X)
  pid <- as.integer(prov); P <- if (provinces) nlevels(prov) else 0L   # P = 0: no province effects
  sid <- as.integer(size); S <- nlevels(size)
  # The coefficients and the province effects are drawn TOGETHER, as one
  # regression on the predictors plus one indicator per province. Drawing them
  # separately would make the chains crawl: a province's effect and its area's
  # average can trade off against each other.
  W <- cbind(X, outer(pid, seq_len(P), "==") * 1)
  M <- K + P
  idx_s <- split(seq_len(n), factor(sid, levels = seq_len(S)))
  WtW <- lapply(idx_s, function(ii) crossprod(W[ii, , drop = FALSE]))
  WtY <- lapply(idx_s, function(ii) crossprod(W[ii, , drop = FALSE], Y[ii, , drop = FALSE]))
  isB <- c(rep(1, K), rep(0, P)); isU <- 1 - isB
  prior_B <- kronecker(diag(D) / 100, diag(isB))        # vague prior on the coefficients
  nkeep <- (iters - burn) %/% thin
  out <- vector("list", chains)
  for (ch in seq_len(chains)) {
    # starting values that differ between chains, so that we can see them meet
    Om  <- replicate(S, diag(runif(D, 0.02, 0.10)^2), simplify = FALSE)
    Sig <- diag(runif(D, 0.01, 0.10)^2)
    keep <- list(B = array(NA_real_, c(nkeep, K, D)), U = array(NA_real_, c(nkeep, P, D)),
                 Om = array(NA_real_, c(nkeep, S, D, D)), Sig = array(NA_real_, c(nkeep, D, D)))
    k <- 0L
    for (it in seq_len(iters)) {
      Oi <- lapply(Om, solve); Si <- solve(Sig)
      # 1. coefficients and province effects, given the covariances: a weighted
      #    regression, in which the prior pulls each province toward zero the
      #    more, the fewer municipalities it has
      Q <- prior_B + kronecker(Si, diag(isU)); rhs <- numeric(M * D)
      for (s in seq_len(S)) {
        if (!length(idx_s[[s]])) next
        Q   <- Q + kronecker(Oi[[s]], WtW[[s]])
        rhs <- rhs + as.vector(WtY[[s]] %*% Oi[[s]])
      }
      Rq <- chol(Q)                                        # Q = Rq'Rq
      Th <- matrix(backsolve(Rq, forwardsolve(t(Rq), rhs) + rnorm(M * D)), M, D)
      Bm <- Th[seq_len(K), , drop = FALSE]; U <- Th[K + seq_len(P), , drop = FALSE]
      # 2. the noise covariance of each size class
      Er <- Y - W %*% Th
      for (s in seq_len(S)) {
        ii <- idx_s[[s]]
        Om[[s]] <- sym(rinvwish(nu0 + length(ii), diag(psi^2, D) + crossprod(Er[ii, , drop = FALSE])))
      }
      # 3. how much provinces differ from each other
      if (P > 0) Sig <- sym(rinvwish(nu0 + P, diag(s0^2, D) + crossprod(U)))
      if (it > burn && (it - burn) %% thin == 0) {
        k <- k + 1L
        keep$B[k, , ] <- Bm; keep$U[k, , ] <- U; keep$Sig[k, , ] <- Sig
        for (s in seq_len(S)) keep$Om[k, s, , ] <- Om[[s]]
      }
    }
    out[[ch]] <- keep
  }
  list(chains = out, K = K, D = D, P = P, S = S, xnames = colnames(X), ynames = colnames(Y),
       provs = levels(prov), sizes = levels(size))
}

# ---------------------------------------------------------------------
# stack_draws(): put the chains one after the other
#   returns a list with B (draws x K x D), U, Om, Sig and the chain of each draw
#   (U and Sig are NULL for the model without province effects)
# ---------------------------------------------------------------------
stack_draws <- function(fit) {
  bind <- function(name) {
    a <- lapply(fit$chains, `[[`, name)
    d <- dim(a[[1]]); n <- d[1]
    res <- array(NA_real_, c(n * length(a), d[-1]))
    for (j in seq_along(a)) {
      rows <- (j - 1L) * n + seq_len(n)
      if (length(d) == 3) res[rows, , ] <- a[[j]] else res[rows, , , ] <- a[[j]]
    }
    res
  }
  n <- dim(fit$chains[[1]]$B)[1]
  list(B = bind("B"), U = if (fit$P > 0) bind("U"), Om = bind("Om"), Sig = if (fit$P > 0) bind("Sig"),
       chain = rep(seq_along(fit$chains), each = n))
}

# ---------------------------------------------------------------------
# convergence(): R-hat and effective sample size of one quantity
#   x      one value per draw (chains stacked as in stack_draws)
#   chain  the chain of each draw
# R-hat compares the chains: below 1.01 they agree. The effective sample
# size says how many independent draws the correlated draws are worth.
# ---------------------------------------------------------------------
convergence <- function(x, chain) {
  m <- matrix(x, ncol = max(chain))         # iterations x chains
  c(rhat = posterior::rhat(m), ess = posterior::ess_bulk(m))
}

# ---------------------------------------------------------------------
# stan_to_draws(): turn a Stan fit of effects_model.stan into the same layout
# as stack_draws(), so that the same prediction code can use either
# ---------------------------------------------------------------------
stan_to_draws <- function(fit, K, D, P, S) {
  dm <- posterior::as_draws_matrix(fit$draws(c("B", "U", "Sigma", "Omega")))
  nd <- nrow(dm)
  get <- function(prefix, dims) {
    a <- array(NA_real_, c(nd, dims))
    grid <- as.matrix(expand.grid(lapply(dims, seq_len)))
    for (g in seq_len(nrow(grid))) {
      col <- sprintf("%s[%s]", prefix, paste(grid[g, ], collapse = ","))
      a[cbind(seq_len(nd), matrix(rep(grid[g, ], each = nd), nd))] <- dm[, col]
    }
    a
  }
  ch <- posterior::as_draws_df(fit$draws("lp__"))$.chain      # chain of each draw
  list(B = get("B", c(K, D)), U = get("U", c(P, D)), Om = get("Omega", c(S, D, D)),
       Sig = get("Sigma", c(D, D)), chain = ch)
}
