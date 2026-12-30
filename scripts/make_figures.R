# make_figures.R
# ==============
# The figures of the README and the report, from the records of the runs and the data. Start it in the project folder:
#
#     Rscript scripts/make_figures.R      # -> report/figures/{risk_ratios,rates}.png

pkgload::load_all(quiet = TRUE)

paths <- read_settings("paths")
metrics <- function(label) read_run(file.path(paths$experiments, "01_aspirin_effect", label))$metrics

save_figure(plot_risk_ratios(summary_rows(metrics("r01_adjusted_smoking"), metrics("r02_report"))),
            file.path(paths$figures, "risk_ratios.png"), width = 8.5, height = 2.4)
save_figure(plot_rates(group_rates(load_data(paths$data))), file.path(paths$figures, "rates.png"), width = 8.5, height = 3.4)
cat("written to ", paths$figures, "\n", sep = "")
