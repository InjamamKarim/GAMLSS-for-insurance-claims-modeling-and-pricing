# GAMLSS for Insurance Claims Modeling and Pricing

A CPU-friendly R data science project applying **GAMLSS** (Generalized Additive Models for Location, Scale, and Shape) to third-party motor insurance claims modeling and risk pricing using the `LGAclaims` dataset (`gamlss.data`, 176 local government areas in New South Wales, Australia).

## Project Structure

```text
.
├── R/
│   ├── 00_utils.R                            # Shared directory & PNG plotting helpers
│   ├── 01_setup_and_eda.R                    # Step 1-2: Data loading, summary stats, EDA plots
│   ├── 02_model_fitting.R                    # Step 3-5: Overdispersion test, NBI/ZIP/PIG models, GAIC
│   ├── 03_diagnostics_and_glm_comparison.R   # Step 6-7: Residual plots, worm plots, Q.stats, GLM vs GAMLSS
│   └── 04_business_pricing_and_forecasting.R # Step 8-9: Risk pricing by LGA/SD & 90% prediction intervals
├── tests/
│   └── test_pipeline.R                       # Automated verification of outputs, convergence, and intervals
├── outputs/
│   ├── figures/                              # Generated diagnostic and pricing PNG charts
│   ├── tables/                               # Generated CSV summaries and forecasts
│   └── models/                               # Saved RDS object containing fitted models
├── run_all.R                                 # End-to-end pipeline runner
└── README.md
```

## Prerequisites

Install the required CRAN packages (once):

```r
install.packages(c("gamlss", "gamlss.data", "gamlss.dist", "MASS", "dplyr"))
```

## How to Run

Execute the full pipeline and verification suite from the project root:

```bash
Rscript run_all.R
Rscript tests/test_pipeline.R
```

The entire pipeline runs on CPU in ~7 seconds.

## Key Observed Results

1. **Severe Overdispersion in Claims (`Step 3`)**:
   - `Claims` has mean `586.69` and variance `1,027,262` (variance-to-mean ratio `1750.95`), with only `2` zero-claim LGAs.
   - A standard Poisson GLM (`glm(..., family = poisson)`) yields residual deviance `8228.2` on `172` df (`Deviance / df = 47.84`, AIC `9461.9`), confirming severe overdispersion.

2. **Model Selection via GAIC (`Step 4-5`)**:

| Model | df | Global Deviance | AIC (k = 2) | BIC (k = log(n)) |
|---|---:|---:|---:|---:|
| `m2` (NBI with P-Splines `pb()`) | 16.52 | 1929.37 | **1962.42** | 2014.81 |
| `m4` (PIG) | 6.00 | 1968.90 | 1980.90 | **1999.93** |
| `m_step` (NBI Stepwise) | 6.00 | 1975.09 | 1987.09 | 2006.11 |
| `m1` (NBI Linear) | 7.00 | 1974.73 | 1988.73 | 2010.92 |
| `m3` (ZIP) | 6.00 | 9489.93 | 9501.93 | 9520.95 |

3. **GAMLSS vs. Traditional Negative Binomial GLM (`Step 7`)**:
   - `MASS::glm.nb`: AIC = `1995.17` (`df = 5`)
   - GAMLSS `m1` (NBI Linear, modeling both $\mu$ and $\sigma$): AIC = `1988.73` (`df = 7`)
   - GAMLSS `m2` (NBI P-Splines): AIC = `1962.42` (`df = 16.52`)

4. **Business Pricing & Probabilistic Forecasting (`Step 8-9`)**:
   - High-risk LGAs (e.g., Bankstown, Blacktown, Fairfield, Sydney, Parramatta in Statistical Division 1) are ranked by predicted frequency $\hat{\mu}$ alongside their area-specific dispersion $\hat{\sigma}$.
   - Using `qNBI()` with fitted $(\hat{\mu}, \hat{\sigma})$ from `m1`, 90% prediction intervals achieve **90.9% empirical coverage** (`160 / 176` LGAs).
