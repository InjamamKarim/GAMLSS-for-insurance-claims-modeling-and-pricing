# Step 3, 4, 5: Distribution Selection, GAMLSS Model Fitting, and GAIC Selection

suppressPackageStartupMessages({
  library(gamlss)
  library(gamlss.data)
  library(gamlss.dist)
})

source("R/00_utils.R")
ensure_output_dirs()

data(LGAclaims)

cat("=== Step 3: Test for Overdispersion (Poisson GLM) ===\n")
glm_pois <- glm(
  Claims ~ L_Accidents + L_Population + Pop_density,
  family = poisson(link = "log"),
  data = LGAclaims
)
print(summary(glm_pois))

disp_ratio <- deviance(glm_pois) / df.residual(glm_pois)
cat(sprintf(
  "Poisson Residual Deviance / df = %.2f (>> 1 indicates severe overdispersion)\n\n",
  disp_ratio
))

cat("=== Step 4: Fit GAMLSS Models ===\n")

# 4.1 Baseline GAMLSS with Negative Binomial type I (NBI)
# mu = location (mean), sigma = scale (dispersion)
m1 <- gamlss(
  Claims ~ L_Accidents + L_Population + Pop_density,
  sigma.fo = ~ L_Accidents + L_Population,
  data = LGAclaims,
  family = NBI,
  trace = FALSE
)
cat("--- Model m1 (NBI Linear) ---\n")
print(summary(m1))

# 4.2 Adding Smooth Terms (P-Splines via pb())
m2 <- gamlss(
  Claims ~ pb(L_Accidents) + pb(L_Population) + Pop_density,
  sigma.fo = ~ pb(L_Accidents) + L_Population,
  data = LGAclaims,
  family = NBI,
  trace = FALSE
)
cat("\n--- Model m2 (NBI with P-Splines) ---\n")
print(summary(m2))

save_png_plot("outputs/figures/03_m2_smooth_terms.png", {
  term.plot(m2, what = "mu", pages = 1, ask = FALSE)
}, width = 1400, height = 700, res = 150)

# 4.3 Alternative Distributions: ZIP and PIG
m3 <- gamlss(
  Claims ~ L_Accidents + L_Population + Pop_density,
  sigma.fo = ~ L_Accidents,
  data = LGAclaims,
  family = ZIP,
  trace = FALSE
)
cat("\n--- Model m3 (Zero-Inflated Poisson) ---\n")
print(summary(m3))

m4 <- gamlss(
  Claims ~ L_Accidents + L_Population + Pop_density,
  sigma.fo = ~ L_Accidents,
  data = LGAclaims,
  family = PIG,
  trace = FALSE
)
cat("\n--- Model m4 (Poisson-Inverse Gaussian) ---\n")
print(summary(m4))

cat("\n=== Step 5: Model Selection with GAIC ===\n")
gaic_aic <- GAIC(m1, m2, m3, m4, k = 2)
gaic_bic <- GAIC(m1, m2, m3, m4, k = log(nrow(LGAclaims)))

cat("\n--- GAIC (k = 2, AIC) ---\n")
print(gaic_aic)

cat("\n--- GAIC (k = log(n), BIC) ---\n")
print(gaic_bic)

# Automated stepwise selection starting from m1
cat("\n--- Stepwise Selection (stepGAIC) on m1 ---\n")
m_step <- stepGAIC(
  m1,
  scope = list(
    lower = ~ 1,
    upper = ~ L_Accidents + L_Population + Pop_density
  ),
  trace = FALSE
)
print(summary(m_step))

# Save comparison table
model_comp <- data.frame(
  Model = c("m1 (NBI Linear)", "m2 (NBI P-Splines)", "m3 (ZIP)", "m4 (PIG)", "m_step (NBI Stepwise)"),
  df = c(m1$df.fit, m2$df.fit, m3$df.fit, m4$df.fit, m_step$df.fit),
  Global_Deviance = c(deviance(m1), deviance(m2), deviance(m3), deviance(m4), deviance(m_step)),
  AIC = c(AIC(m1), AIC(m2), AIC(m3), AIC(m4), AIC(m_step)),
  BIC = c(
    GAIC(m1, k = log(nrow(LGAclaims))),
    GAIC(m2, k = log(nrow(LGAclaims))),
    GAIC(m3, k = log(nrow(LGAclaims))),
    GAIC(m4, k = log(nrow(LGAclaims))),
    GAIC(m_step, k = log(nrow(LGAclaims)))
  )
)
model_comp <- model_comp[order(model_comp$AIC), ]
write.csv(model_comp, "outputs/tables/02_model_comparison_gaic.csv", row.names = FALSE)

# Save fitted objects for downstream scripts
saveRDS(
  list(glm_pois = glm_pois, m1 = m1, m2 = m2, m3 = m3, m4 = m4, m_step = m_step),
  "outputs/models/fitted_models.rds"
)

cat("Fitted models and GAIC comparison saved to outputs/.\n")
