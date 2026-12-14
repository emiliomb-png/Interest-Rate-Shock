# Effects of a Monetary Policy Shock: A Bayesian SVAR with MCMC

This project estimates a Bayesian structural vector autoregression (SVAR) on U.S. macroeconomic data to study how a surprise rise in the federal funds rate affects production, unemployment and prices. It was written for a class blog post.

## Files

| File | Description |
|------|-------------|
| `Rate_shock.R` | Main script: downloads the data, estimates the model, checks MCMC convergence, and saves the figures |
| `raw_data.png` | Plot of the five raw series, one panel each (created by the script) |
| `mcmc_trace.png` | Trace and density plots of selected parameters (created by the script) |
| `irf_monetary_shock.png` | Impulse responses to the monetary policy shock with credible bands (created by the script) |

## Data

All series are monthly, come from FRED (Federal Reserve Economic Data), and cover 1985 to 2019.

| FRED code | Variable | Transformation |
|-----------|----------|----------------|
| `INDPRO` | Industrial production index | 100 x log |
| `UNRATE` | Unemployment rate (%) | none |
| `CPIAUCSL` | Consumer price index | 100 x log |
| `PPIACO` | Producer price index, all commodities | 100 x log |
| `FEDFUNDS` | Effective federal funds rate (%) | none |

## Model

- **Reduced form:** a VAR with 6 lags of the five variables.
- **Identification:** recursive (Cholesky) ordering, in the order listed above. Output, unemployment and prices do not react to the policy rate within the month, while the rate reacts to them. The policy shock is the last (fifth) structural shock.
- **Estimation:** Bayesian, with the default priors of the `bsvars` package. The posterior is sampled with MCMC: 1,000 burn-in draws followed by 10,000 retained draws (random seed 123).
- **Convergence checks:** trace and density plots, effective sample size, Geweke diagnostic and autocorrelations for selected elements of the structural matrix `B`.
- **Output:** posterior impulse responses over 48 months, with 68% and 90% credible bands around the posterior median.

## Requirements

- R (4.x recommended)
- An internet connection (the script downloads the data from FRED)
- R packages: `quantmod`, `bsvars`, `coda`

```r
install.packages(c("quantmod", "bsvars", "coda"))
```

## How to run

1. Put `Rate_shock.R` in a folder and set it as the working directory, for example `setwd("path/to/folder")`.
2. Run the script from R or RStudio:

   ```r
   source("Rate_shock.R")
   ```

3. The three figures are saved in the working directory. The convergence diagnostics are printed in the console.

Running the MCMC takes from under a minute to a few minutes, depending on the computer.

## Main results

After a surprise increase in the federal funds rate (about 0.15 percentage points on impact, peaking near 0.3 after roughly ten months):

- Industrial production rises (about 0.4%).
- The unemployment rate falls slightly (about 0.05 percentage points after a year).
- Consumer prices rise steadily (about 0.3% after four years), and commodity prices drift upward with wide uncertainty.

This is the opposite of the textbook prediction (the "price puzzle"). The likely reason is that the recursive assumption does not fully isolate a pure policy surprise: the Fed probably raises rates when it expects strong growth and inflation, using information that is not in the five variables. Adding forward-looking variables, such as inflation expectations, is a natural extension.

## Notes and limitations

- Function and object names in `bsvars` can change between package versions. If the script fails after an update, check the package documentation (the structure of `post$posterior$B` and the impulse response array).
- The posterior of some elements of `B` can be bimodal because of sign normalization. This does not affect the monetary shock responses reported here.
- The sample includes years with interest rates near zero (2009 to 2015), which may blur the estimated effects.
