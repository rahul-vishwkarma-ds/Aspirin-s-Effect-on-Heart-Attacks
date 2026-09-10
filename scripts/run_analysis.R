# ==============================================================================
# Aspirin's Effect on Heart Attacks - Main Execution Script
# ==============================================================================

# Suppress default Rplots.pdf generation
pdf(NULL)

# 1. Load helper functions
source("R/data_prep.R")
source("R/plotting_helpers.R")

# 2. Prepare Data
dataset <- prep_aspirin_data()

# Ensure output directory for figures exists
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

# 3. Generate Visualizations
plot_relative_frequency(dataset, "Group", out_path = "output/figures/freq_group.png")
plot_relative_frequency(dataset, "Smoking", out_path = "output/figures/freq_smoking.png")
plot_relative_frequency(dataset, "Age", out_path = "output/figures/freq_age.png")

# 4. Statistical Analysis

cat("\n======================================================\n")
cat("                ANALYSIS BY GROUP                     \n")
cat("======================================================\n")
table_group <- table(dataset$Group, dataset$HeartAttack)
calculate_statistics(table_group)


cat("\n======================================================\n")
cat("               ANALYSIS BY SMOKING                    \n")
cat("======================================================\n")
table_smoking <- table(dataset$Smoking, dataset$HeartAttack)
calculate_statistics(table_smoking)

message("\nExecution complete! Plots saved to output/figures/ and cleaned data saved to data/processed_data/")
