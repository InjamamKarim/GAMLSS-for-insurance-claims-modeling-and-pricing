# Verification script to validate all generated artifacts, models, and forecasts

expected_tables <- c(
  "outputs/tables/01_eda_summary.csv",
  "outputs/tables/02_model_comparison_gaic.csv",
  "outputs/tables/03_glm_vs_gamlss_aic.csv",
  "outputs/tables/04_top10_high_risk_lgas.csv",
  "outputs/tables/05_risk_by_statistical_division.csv",
  "outputs/tables/06_probabilistic_forecasts.csv"
)

expected_figures <- c(
  "outputs/figures/01_pairwise_scatter.png",
  "outputs/figures/02_claims_distribution.png",
  "outputs/figures/03_m2_smooth_terms.png",
  "outputs/figures/04_m1_residual_diagnostics.png",
  "outputs/figures/05_m2_residual_diagnostics.png",
  "outputs/figures/06_m1_worm_plot.png",
  "outputs/figures/07_m1_worm_plot_by_accidents.png",
  "outputs/figures/08_m2_worm_plot.png",
  "outputs/figures/09_glm_vs_gamlss_fitted.png",
  "outputs/figures/10_risk_by_statistical_division.png",
  "outputs/figures/11_probabilistic_forecast_intervals.png"
)

for (f in c(expected_tables, expected_figures, "outputs/models/fitted_models.rds")) {
  stopifnot(file.exists(f))
  stopifnot(file.info(f)$size > 0)
}

models <- readRDS("outputs/models/fitted_models.rds")
stopifnot(models$m1$converged, models$m2$converged)

forecasts <- read.csv("outputs/tables/06_probabilistic_forecasts.csv")
stopifnot(nrow(forecasts) == 176)
stopifnot(!anyNA(forecasts))
stopifnot(all(forecasts$pred_lower <= forecasts$pred_median))
stopifnot(all(forecasts$pred_median <= forecasts$pred_upper))

cat("ALL VERIFICATION CHECKS PASSED (176 LGAs, 6 tables, 11 figures, converged models).\n")
