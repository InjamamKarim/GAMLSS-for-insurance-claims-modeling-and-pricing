# Step 1 & 2: Environment Setup, Data Loading, and Exploratory Data Analysis
# Dataset: LGAclaims (gamlss.data) - 176 LGAs in New South Wales, Australia

suppressPackageStartupMessages({
  library(gamlss)
  library(gamlss.data)
  library(gamlss.dist)
})

source("R/00_utils.R")
ensure_output_dirs()

cat("=== Step 1 & 2: Loading LGAclaims Dataset ===\n")
data(LGAclaims)

cat("\n--- Dataset Structure ---\n")
str(LGAclaims)

cat("\n--- Summary Statistics ---\n")
print(summary(LGAclaims))

cat("\n--- Missing Values per Column ---\n")
na_counts <- colSums(is.na(LGAclaims))
print(na_counts)

cat("\nZero-claim LGAs:", sum(LGAclaims$Claims == 0), "\n")
cat("Claims Mean:", mean(LGAclaims$Claims), "| Variance:", var(LGAclaims$Claims),
    "| Var/Mean Ratio:", var(LGAclaims$Claims) / mean(LGAclaims$Claims), "\n")

# Save summary statistics table
summary_df <- data.frame(
  Variable = names(LGAclaims),
  Class = sapply(LGAclaims, function(x) paste(class(x), collapse = ", ")),
  Missing = as.integer(na_counts),
  Min = sapply(LGAclaims, function(x) if (is.numeric(x)) round(min(x), 4) else NA),
  Median = sapply(LGAclaims, function(x) if (is.numeric(x)) round(median(x), 4) else NA),
  Mean = sapply(LGAclaims, function(x) if (is.numeric(x)) round(mean(x), 4) else NA),
  Max = sapply(LGAclaims, function(x) if (is.numeric(x)) round(max(x), 4) else NA),
  row.names = NULL
)
write.csv(summary_df, "outputs/tables/01_eda_summary.csv", row.names = FALSE)

# Visual Exploration: Pairwise scatter plots
save_png_plot("outputs/figures/01_pairwise_scatter.png", {
  with(LGAclaims, plot(
    data.frame(Claims, Pop_density, KI, Accidents, Population),
    main = "LGAclaims: Pairwise Scatter Plots",
    pch = 19,
    col = rgb(0.15, 0.35, 0.65, 0.6)
  ))
}, width = 1400, height = 1200, res = 150)

# Distribution of Claims (histogram + log-scale)
save_png_plot("outputs/figures/02_claims_distribution.png", {
  par(mfrow = c(1, 2))
  hist(LGAclaims$Claims, breaks = 30, col = "#2C5F8A", border = "white",
       main = "Distribution of Third-Party Claims",
       xlab = "Claims", ylab = "Frequency")
  hist(log1p(LGAclaims$Claims), breaks = 25, col = "#4E8C6F", border = "white",
       main = "Distribution of log(1 + Claims)",
       xlab = "log(1 + Claims)", ylab = "Frequency")
}, width = 1400, height = 650, res = 150)

cat("EDA figures and summary table saved to outputs/.\n")
