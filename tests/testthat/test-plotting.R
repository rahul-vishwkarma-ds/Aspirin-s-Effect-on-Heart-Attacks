# The numbers behind the figures, and that the figures can be drawn.

data <- load_data()
metrics <- analyze(data, read_settings("analysis"))
report <- analyze(data, read_settings("analysis", list(adjust_for = character(), test = "pearson")))

test_that("the rows of a run are its result and its strata", {
  rows <- risk_ratio_rows(metrics)
  expect_identical(rows$label, c("All men, adjusted", "Smoker: No", "Smoker: Yes"))
  expect_equal(rows$estimate, c(metrics$risk_ratio$estimate, metrics$strata$risk_ratio))
  expect_identical(rows$main, c(TRUE, FALSE, FALSE))
})

test_that("a run without adjustment has one row", {
  expect_identical(risk_ratio_rows(report)$label, "All men, not adjusted")
})

test_that("strata without a ratio are not drawn", {
  incomplete <- metrics
  incomplete$strata$risk_ratio[2] <- NA
  expect_identical(risk_ratio_rows(incomplete)$label, c("All men, adjusted", "Smoker: No"))
})

test_that("the main figure compares the new result, the report, smokers and non-smokers", {
  rows <- summary_rows(metrics, report)
  expect_identical(rows$label, c("All men, adjusted for smoking", "All men, first report", "Non-smokers", "Smokers"))
  expect_equal(round(rows$estimate, 2), c(0.46, 0.42, 0.41, 0.60))
})

test_that("the rates are shares within each group", {
  rates <- group_rates(data)
  smokers <- rates[rates$panel == "By smoking" & rates$level == "Smokers", ]
  expect_equal(smokers$rate[smokers$group == "Aspirin"], 75 / 1469)
  expect_equal(smokers$rate[smokers$group == "Placebo"], 219 / 2560)
  expect_identical(nrow(rates), 14L)
})

test_that("the figures are drawn without warnings", {
  file <- withr::local_tempfile(fileext = ".png")
  expect_no_warning(save_figure(plot_risk_ratios(summary_rows(metrics, report)), file, width = 7, height = 2.4))
  expect_gt(file.size(file), 5000)
  expect_no_warning(save_figure(plot_rates(group_rates(data)), file, width = 7, height = 3))
  expect_gt(file.size(file), 5000)
})
