# Step 8 & 9: Business Interpretation, Risk Pricing, and Probabilistic Forecasting

suppressPackageStartupMessages({
  library(gamlss)
  library(gamlss.data)
  library(gamlss.dist)
  library(dplyr)
})

source("R/00_utils.R")
ensure_output_dirs()

data(LGAclaims)
models <- readRDS("outputs/models/fitted_models.rds")
m1 <- models$m1

cat("=== Step 8: Business Interpretation and Pricing Application ===\n")

# 8.1 Understanding the Parameters
cat("\n--- Coefficients for mu (Expected Claim Frequency) ---\n")
print(coef(m1, what = "mu"))

cat("\n--- Coefficients for sigma (Dispersion / Risk Variability) ---\n")
print(coef(m1, what = "sigma"))

# 8.2 Computing Expected Claim Frequency & Dispersion
LGAclaims$predicted_freq <- as.numeric(fitted(m1, what = "mu"))
LGAclaims$predicted_sigma <- as.numeric(fitted(m1, what = "sigma"))

top_10_risk <- LGAclaims %>%
  arrange(desc(predicted_freq)) %>%
  dplyr::select(LGA, SD, Claims, predicted_freq, predicted_sigma) %>%
  head(10)

cat("\n--- Top 10 Highest-Risk LGAs (by Predicted Claim Frequency) ---\n")
print(top_10_risk)
write.csv(top_10_risk, "outputs/tables/04_top10_high_risk_lgas.csv", row.names = FALSE)

# 8.3 Visualizing Risk by Statistical Division
sd_summary <- LGAclaims %>%
  group_by(SD) %>%
  summarise(
    n_lgas = n(),
    avg_actual_claims = mean(Claims),
    avg_pred_freq = mean(predicted_freq),
    avg_pred_sigma = mean(predicted_sigma),
    .groups = "drop"
  ) %>%
  arrange(desc(avg_pred_freq))

cat("\n--- Risk Summary by Statistical Division (SD) ---\n")
print(sd_summary)
write.csv(sd_summary, "outputs/tables/05_risk_by_statistical_division.csv", row.names = FALSE)

save_png_plot("outputs/figures/10_risk_by_statistical_division.png", {
  par(mar = c(5, 5, 4, 2))
  barplot(
    sd_summary$avg_pred_freq,
    names.arg = paste("SD", sd_summary$SD),
    col = "#2C5F8A",
    border = "white",
    las = 2,
    main = "Average Predicted Claim Frequency by Statistical Division",
    xlab = "Statistical Division (SD)",
    ylab = "Average Predicted Claims"
  )
  grid(nx = NA, ny = NULL)
}, width = 1200, height = 800, res = 150)

cat("\n=== Step 9: Probabilistic Forecasting (90% Prediction Intervals) ===\n")
mu_hat <- fitted(m1, what = "mu")
sigma_hat <- fitted(m1, what = "sigma")

LGAclaims$pred_median <- qNBI(0.50, mu = mu_hat, sigma = sigma_hat)
LGAclaims$pred_lower  <- qNBI(0.05, mu = mu_hat, sigma = sigma_hat)
LGAclaims$pred_upper  <- qNBI(0.95, mu = mu_hat, sigma = sigma_hat)

# Empirical 90% coverage
in_interval <- (LGAclaims$Claims >= LGAclaims$pred_lower) &
               (LGAclaims$Claims <= LGAclaims$pred_upper)
coverage_90 <- mean(in_interval)
cat(sprintf("Empirical 90%% Prediction Interval Coverage: %.1f%% (%d / %d LGAs)\n",
            100 * coverage_90, sum(in_interval), nrow(LGAclaims)))

forecast_preview <- LGAclaims %>%
  dplyr::select(LGA, SD, Claims, predicted_freq, pred_lower, pred_median, pred_upper)

cat("\n--- Probabilistic Forecast Preview (First 10 LGAs) ---\n")
print(head(forecast_preview, 10))
write.csv(forecast_preview, "outputs/tables/06_probabilistic_forecasts.csv", row.names = FALSE)

# Plot actual vs predicted with 90% prediction intervals (sorted by predicted_freq)
ord <- order(LGAclaims$predicted_freq)
df_ord <- LGAclaims[ord, ]

save_png_plot("outputs/figures/11_probabilistic_forecast_intervals.png", {
  idx <- seq_len(nrow(df_ord))
  ylim_max <- max(df_ord$pred_upper, df_ord$Claims) * 1.05
  plot(
    idx, df_ord$predicted_freq,
    type = "l", lwd = 2, col = "#1F4E78",
    ylim = c(0, ylim_max),
    xlab = "LGA Rank (Ordered by Predicted Frequency)",
    ylab = "Number of Claims",
    main = sprintf("GAMLSS (NBI) 90%% Prediction Intervals vs Actual Claims (Coverage: %.1f%%)",
                   100 * coverage_90)
  )
  polygon(
    c(idx, rev(idx)),
    c(df_ord$pred_lower, rev(df_ord$pred_upper)),
    col = rgb(0.18, 0.45, 0.70, 0.2),
    border = NA
  )
  lines(idx, df_ord$predicted_freq, lwd = 2, col = "#1F4E78")
  points(idx, df_ord$Claims, pch = 16, cex = 0.65, col = rgb(0.85, 0.25, 0.15, 0.75))
  legend(
    "topleft",
    legend = c("Predicted Mean (mu)", "90% Prediction Interval", "Actual Claims"),
    col = c("#1F4E78", rgb(0.18, 0.45, 0.70, 0.4), rgb(0.85, 0.25, 0.15, 0.85)),
    lty = c(1, NA, NA),
    lwd = c(2, NA, NA),
    pch = c(NA, 15, 16),
    pt.cex = c(1, 1.8, 0.9),
    bty = "n"
  )
}, width = 1400, height = 850, res = 150)

cat("Pricing and probabilistic forecasting outputs saved to outputs/.\n")
