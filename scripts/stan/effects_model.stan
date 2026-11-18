// =====================================================================
//  effects_model.stan -- the model of helpers/bayes.R, written in Stan
//
//  Used only as a CHECK of the hand-written Gibbs sampler: same data, same
//  model, same priors, but a completely different algorithm (Hamiltonian
//  Monte Carlo). If the two give the same answers, the sampler is right.
//  Called by 06_bounds_bayes.R through the cmdstanr package.
//
//  y_i = B' x_i + u_p(i) + e_i,   u_p ~ N(0, Sigma),   e_i ~ N(0, Omega_s(i))
//
//  The municipalities must be sorted by size class: class s occupies rows
//  start[s] to start[s] + len[s] - 1. This lets the likelihood of a whole
//  size class be computed in one matrix operation, which is much faster.
// =====================================================================
data {
  int<lower=1> N;                       // concurrent municipalities
  int<lower=1> K;                       // predictors
  int<lower=1> D;                       // effects per municipality (4)
  int<lower=1> P;                       // provinces
  int<lower=1> S;                       // size classes
  matrix[N, K] X;                       // predictors
  matrix[N, D] y;                       // effects
  array[N] int<lower=1, upper=P> prov;  // province of each municipality
  array[S] int<lower=1> start;          // first row of each size class
  array[S] int<lower=1> len;            // rows in each size class
  real<lower=0> s0;                     // prior scale of province differences
  real<lower=0> psi;                    // prior scale of municipality noise
  real<lower=0> nu0;                    // prior degrees of freedom
}
parameters {
  matrix[K, D] B;                       // coefficients
  cov_matrix[D] Sigma;                  // spread of province effects
  array[S] cov_matrix[D] Omega;         // municipality noise, by size class
  matrix[P, D] Z;                       // standardised province effects
}
transformed parameters {
  matrix[P, D] U = Z * cholesky_decompose(Sigma)';   // province effects
}
model {
  matrix[N, D] resid = y - X * B - U[prov];
  to_vector(B) ~ normal(0, 10);
  to_vector(Z) ~ std_normal();
  Sigma ~ inv_wishart(nu0, diag_matrix(rep_vector(square(s0), D)));
  for (s in 1:S) {
    matrix[D, D] L = cholesky_decompose(Omega[s]);
    Omega[s] ~ inv_wishart(nu0, diag_matrix(rep_vector(square(psi), D)));
    // multivariate normal log-likelihood of the size class, in one step
    target += -len[s] * sum(log(diagonal(L)))
              - 0.5 * sum(square(mdivide_left_tri_low(L, resid[start[s]:(start[s] + len[s] - 1)]')));
  }
}
