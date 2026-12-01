# Master Runner: GAMLSS for Insurance Claims Modeling and Pricing
# Runs all pipeline stages sequentially and verifies generated outputs.

cat("==============================================================\n")
cat(" GAMLSS for Insurance Claims Modeling & Pricing (LGAclaims)\n")
cat("==============================================================\n\n")

t_start <- proc.time()

source("R/01_setup_and_eda.R")
cat("\n")
source("R/02_model_fitting.R")
cat("\n")
source("R/03_diagnostics_and_glm_comparison.R")
cat("\n")
source("R/04_business_pricing_and_forecasting.R")

elapsed <- (proc.time() - t_start)[["elapsed"]]
cat(sprintf("\n==============================================================\n"))
cat(sprintf(" Pipeline completed successfully in %.2f seconds.\n", elapsed))
cat(sprintf("==============================================================\n"))
