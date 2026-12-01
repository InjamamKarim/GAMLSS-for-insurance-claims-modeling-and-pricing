# Step 6 & 7: Model Diagnostics and Traditional GLM Comparison

suppressPackageStartupMessages({
  library(gamlss)
  library(gamlss.data)
  library(gamlss.dist)
  library(MASS)
})

source("R/00_utils.R")
ensure_output_dirs()

data(LGAclaims)
models <- readRDS("outputs/models/fitted_models.rds")
m1 <- models$m1
m2 <- models$m2

cat("=== Step 6: Model Diagnostics ===\n")

# 6.1 Residual Diagnostic Plots (normalized quantile residuals)
save_png_plot("outputs/figures/04_m1_residual_diagnostics.png", {
  plot(m1)
}, width = 1400, height = 1000, res = 150)

save_png_plot("outputs/figures/05_m2_residual_diagnostics.png", {
  plot(m2)
}, width = 1400, height = 1000, res = 150)

# 6.2 Worm Plots
save_png_plot("outputs/figures/06_m1_worm_plot.png", {
  wp(m1, ylim.all = 1.5)
}, width = 1100, height = 900, res = 150)

save_png_plot("outputs/figures/07_m1_worm_plot_by_accidents.png", {
  wp(m1, xvar = LGAclaims$L_Accidents, ylim.all = 1.5)
}, width = 1400, height = 1000, res = 150)

save_png_plot("outputs/figures/08_m2_worm_plot.png", {
  wp(m2, ylim.all = 1.5)
}, width = 1100, height = 900, res = 150)

# 6.3 Q-Statistics for residual normality
cat("\n--- Q-Statistics for m1 (NBI Linear) ---\n")
q_m1 <- Q.stats(m1, xvar = LGAclaims$L_Accidents, n.inter = 10)
print(q_m1)

cat("\n--- Q-Statistics for m2 (NBI P-Splines) ---\n")
q_m2 <- Q.stats(m2, xvar = LGAclaims$L_Accidents, n.inter = 10)
print(q_m2)

cat("\n=== Step 7: Compare GAMLSS with Traditional Negative Binomial GLM ===\n")
glm_nb <- glm.nb(
  Claims ~ L_Accidents + L_Population + Pop_density,
  data = LGAclaims
)
print(summary(glm_nb))

cat("\n--- AIC Comparison: GLM (NegBin) vs GAMLSS (m1, m2) ---\n")
glm_gamlss_aic <- AIC(glm_nb, m1, m2)
print(glm_gamlss_aic)

write.csv(
  data.frame(Model = rownames(glm_gamlss_aic), glm_gamlss_aic, row.names = NULL),
  "outputs/tables/03_glm_vs_gamlss_aic.csv",
  row.names = FALSE
)

# Compare fitted values
fitted_glm <- fitted(glm_nb)
fitted_gamlss <- fitted(m1)

save_png_plot("outputs/figures/09_glm_vs_gamlss_fitted.png", {
  plot(
    fitted_glm, fitted_gamlss,
    xlab = "Traditional GLM (NegBin) Fitted Claims",
    ylab = "GAMLSS (NBI m1) Fitted Claims",
    main = "GLM vs GAMLSS Fitted Values",
    pch = 19,
    col = rgb(0.15, 0.45, 0.70, 0.7)
  )
  abline(0, 1, col = "red", lty = 2, lwd = 2)
  grid()
}, width = 1100, height = 900, res = 150)

models$glm_nb <- glm_nb
saveRDS(models, "outputs/models/fitted_models.rds")

cat("Diagnostics and GLM comparison saved to outputs/.\n")
