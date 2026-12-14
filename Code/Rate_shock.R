install.packages("quantmod")
install.packages("bsvars")

library(quantmod)
library(bsvars)
library(coda)


# 1. Data
ids <- c("INDPRO","UNRATE","CPIAUCSL","PPIACO","FEDFUNDS")
getSymbols(ids, src = "FRED")
X <- na.omit(merge(INDPRO, UNRATE, CPIAUCSL, PPIACO, FEDFUNDS)["1985/2019"])

# Raw data plot: five series, one panel each
png("raw_data.png", 1400, 1000, res = 130)
par(mfrow = c(3, 2), mar = c(3, 4, 3, 1))
labs <- c("Industrial production (index)", "Unemployment rate (%)",
          "CPI (index)", "Producer price index, all commodities", "Federal funds rate (%)")
for (i in 1:5) {
  plot(index(X), coredata(X[, i]), type = "l", lwd = 1.5,
       main = labs[i], xlab = "", ylab = "")
}
dev.off()

X$INDPRO <- 100*log(X$INDPRO); X$CPIAUCSL <- 100*log(X$CPIAUCSL); X$PPIACO <- 100*log(X$PPIACO)
Y <- coredata(X); colnames(Y) <- ids

# 2. Model: recursive (Cholesky) identification, 6 lags
N <- ncol(Y)
B <- lower.tri(matrix(0, N, N), diag = TRUE)
set.seed(123)
spec <- specify_bsvar$new(Y, p = 6, B = B)
spec <- estimate(spec, S = 1000)               # burn-in
post <- estimate(spec, S = 10000)              # posterior draws

# 3. Convergence diagnostics (on structural matrix B, a few elements)
Bd <- post$posterior$B                         # N x N x S
chains <- mcmc(cbind(B11 = Bd[1,1,], B21 = Bd[2,1,], B51 = Bd[5,1,], B55 = Bd[5,5,]))
png("mcmc_trace.png", 1000, 700); plot(chains); dev.off()   # trace + density
print(effectiveSize(chains))                   # effective sample size (want large)
print(geweke.diag(chains))                     # |z| < 2 suggests convergence
print(autocorr.diag(chains))                   # low autocorrelation is good

# 4. Posterior IRFs to the monetary shock (shock 5 = FEDFUNDS)
H <- 48
irf <- compute_impulse_responses(post, horizon = H)   # N x N x (H+1) x S
shock <- 5
resp <- irf[, shock, , ]                       # N x (H+1) x S
q <- apply(resp, c(1, 2), quantile, probs = c(0.05, 0.16, 0.5, 0.84, 0.95))

# 5. Plot with 68% and 90% credible bands, and save
png("irf_monetary_shock.png", 1400, 900, res = 130)
par(mfrow = c(2, 3), mar = c(4, 4, 3, 1))
for (i in 1:N) {
  h <- 0:H
  plot(h, q[3, i, ], type = "n", ylim = range(q[, i, ]),
       main = ids[i], xlab = "Months", ylab = "Response")
  polygon(c(h, rev(h)), c(q[1, i, ], rev(q[5, i, ])), col = rgb(0, 0, 1, 0.15), border = NA)
  polygon(c(h, rev(h)), c(q[2, i, ], rev(q[4, i, ])), col = rgb(0, 0, 1, 0.30), border = NA)
  lines(h, q[3, i, ], lwd = 2); abline(h = 0, lty = 2)
}
dev.off()