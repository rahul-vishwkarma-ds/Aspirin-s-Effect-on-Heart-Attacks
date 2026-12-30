# The numbers of the report that was handed in (archive/output/Report_Project_3_Contingency_Tables_Final.pdf), and the
# adjusted numbers of the design.

data <- load_data()
report <- analyze(data, read_settings("analysis", list(adjust_for = character(), test = "pearson")))
adjusted <- analyze(data, read_settings("analysis"))

test_that("table 2: the risk ratio", {
  expect_equal(round(report$risk_ratio$estimate, 5), 0.41698)
  expect_equal(round(report$risk_ratio$low, 6), 0.358704)
  expect_equal(round(report$risk_ratio$high, 7), 0.4847237)
})

test_that("table 3: the odds ratio", {
  expect_equal(round(report$odds_ratio$estimate, 7), 0.4031142)
  expect_equal(round(report$odds_ratio$low, 7), 0.3450062)
  expect_equal(round(report$odds_ratio$high, 7), 0.4710091)
})

test_that("table 4: the chi-squared test", {
  expect_equal(round(report$test$statistic, 2), 139.15)
  expect_equal(report$test$df, 1)
  expect_lt(report$test$p, 2.2e-16)
})

test_that("table 5: smoking and heart attacks", {
  expect_equal(unname(unclass(table(data$Smoker, data$HeartAttack)))[, ], rbind(c(15495, 497), c(3735, 294)),
               ignore_attr = TRUE)
})

test_that("the rates of the two groups in the text", {
  expect_equal(round(100 * c(report$risks$aspirin, report$risks$placebo), 2), c(2.32, 5.57))
})

test_that("adjusted for smoking, aspirin helps a little less", {
  expect_equal(round(unlist(adjusted$risk_ratio), 3), c(estimate = 0.464, low = 0.399, high = 0.539))
  expect_equal(round(unlist(adjusted$odds_ratio), 3), c(estimate = 0.448, low = 0.383, high = 0.524))
  expect_equal(round(unlist(adjusted$risks$needed_to_treat)), c(estimate = 35, low = 29, high = 43))
  expect_true(adjusted$significant)
})

test_that("the effect differs between smokers and non-smokers", {
  expect_equal(round(adjusted$strata$risk_ratio, 3), c(0.405, 0.597))
  expect_equal(round(adjusted$homogeneity$p, 3), 0.016)
  expect_null(report$homogeneity)
})

test_that("age changes nothing", {
  both <- analyze(data, read_settings("analysis", list(adjust_for = c("Smoker", "Age"))))
  expect_equal(round(both$risk_ratio$estimate, 3), 0.463)
})
