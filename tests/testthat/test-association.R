# The measures of association, against calculations by hand and against R.

strata_of <- function(...) {
  rows <- rbind(...)
  data.frame(stratum = paste("S", seq_len(nrow(rows))), aspirin_attacks = rows[, 1], aspirin_n = rows[, 2],
             placebo_attacks = rows[, 3], placebo_n = rows[, 4])
}
one <- strata_of(c(10, 100, 20, 100))
real <- strata_table(load_data(), "Smoker")

test_that("one stratum gives the plain formulas", {
  se <- sqrt(1 / 10 - 1 / 100 + 1 / 20 - 1 / 100)
  expect_equal(risk_ratio(one, 0.95),
               list(estimate = 0.5, low = 0.5 * exp(-qnorm(0.975) * se), high = 0.5 * exp(qnorm(0.975) * se)))
  odds <- (10 / 90) / (20 / 80)
  se <- sqrt(1 / 10 + 1 / 90 + 1 / 20 + 1 / 80)
  expect_equal(odds_ratio(one, 0.95),
               list(estimate = odds, low = odds * exp(-qnorm(0.975) * se), high = odds * exp(qnorm(0.975) * se)))
  risks <- standardized_risks(one, 0.95)
  expect_equal(c(risks$aspirin, risks$placebo, risks$difference$estimate), c(0.1, 0.2, 0.1))
  expect_equal(risks$needed_to_treat$estimate, 10)
})

test_that("the adjustment finds the effect that a mixture of groups hides", {
  # aspirin halves the risk in both strata, but is taken mostly by people with a high risk
  mixed <- strata_of(c(200, 1000, 40, 100), c(5, 100, 100, 1000))
  together <- strata_of(colSums(mixed[-1]))
  expect_gt(risk_ratio(together, 0.95)$estimate, 1)
  expect_equal(risk_ratio(mixed, 0.95)$estimate, 0.5)
})

test_that("standardized risks weight the strata with all participants", {
  mixed <- strata_of(c(200, 1000, 40, 100), c(5, 100, 100, 1000))
  risks <- standardized_risks(mixed, 0.95)
  expect_equal(risks$aspirin, (0.20 * 1100 + 0.05 * 1100) / 2200)
  expect_equal(risks$placebo, (0.40 * 1100 + 0.10 * 1100) / 2200)
})

test_that("odds ratio, interval and test equal those of R", {
  counts <- array(0, c(2, 2, 2))
  for (k in 1:2) {
    counts[, , k] <- rbind(c(real$aspirin_attacks[k], real$aspirin_n[k] - real$aspirin_attacks[k]),
                           c(real$placebo_attacks[k], real$placebo_n[k] - real$placebo_attacks[k]))
  }
  r <- stats::mantelhaen.test(counts, correct = FALSE)
  ours <- odds_ratio(real, 0.95)
  expect_equal(c(ours$low, ours$estimate, ours$high), unname(c(r$conf.int[1], r$estimate, r$conf.int[2])),
               ignore_attr = TRUE)
  test <- association_test(real, "mantel_haenszel")
  expect_equal(c(test$statistic, test$df, test$p), unname(c(r$statistic, r$parameter, r$p.value)))
})

test_that("the homogeneity test sees equal and different strata", {
  expect_equal(homogeneity_test(strata_of(c(10, 100, 20, 100), c(20, 200, 40, 200)))$p, 1)
  expect_lt(homogeneity_test(strata_of(c(10, 1000, 200, 1000), c(200, 1000, 200, 1000)))$p, 1e-6)
  expect_null(homogeneity_test(one))
})

test_that("the same test for the differences: per 100 men, not relative", {
  expect_equal(homogeneity_test(strata_of(c(10, 100, 20, 100), c(20, 100, 30, 100)), "difference")$p, 1)
  expect_lt(homogeneity_test(strata_of(c(10, 1000, 20, 1000), c(200, 1000, 400, 1000)), "difference")$p, 1e-6)
  # by hand: gap 0.00743 between the differences of smokers and non-smokers, standard error 0.00845
  smoking <- strata_of(c(157, 8518, 340, 7474), c(75, 1469, 219, 2560))
  expect_equal(homogeneity_test(smoking, "difference")$p, 0.3793, tolerance = 1e-3)
  expect_equal(analyze_strata(smoking, "mantel_haenszel", 0.05, 0.95)$homogeneity_difference$p, 0.3793, tolerance = 1e-3)
  expect_null(homogeneity_test(strata_of(c(10, 100, 20, 100), c(0, 50, 0, 50)), "difference"))
})

test_that("a stratum without attacks or with one group has no ratio, but the adjusted one still works", {
  strata <- strata_of(c(10, 100, 20, 100), c(0, 50, 0, 50), c(3, 40, 0, 0))
  result <- analyze_strata(strata, "mantel_haenszel", alpha = 0.05, level = 0.95)
  expect_equal(result$strata$risk_ratio, c(0.5, NA, NA))
  expect_true(is.finite(result$risk_ratio$estimate) && is.finite(result$risk_ratio$low))
  expect_true(is.finite(result$risks$difference$estimate))
})

test_that("without a clear difference, the number needed to treat has no interval", {
  risks <- standardized_risks(strata_of(c(19, 100, 20, 100)), 0.95)
  expect_equal(risks$needed_to_treat, list(estimate = 100, low = NA_real_, high = NA_real_))
})

test_that("a higher risk with aspirin gives no number needed to treat", {
  risks <- standardized_risks(strata_of(c(40, 100, 20, 100)), 0.95)
  expect_equal(risks$needed_to_treat, list(estimate = NA_real_, low = NA_real_, high = NA_real_))
})

test_that("data in which nothing can be compared stop", {
  expect_error(analyze_strata(strata_of(c(0, 100, 0, 100)), "pearson", 0.05, 0.95), "no heart attacks")
  expect_error(analyze_strata(strata_of(c(5, 100, 0, 0)), "pearson", 0.05, 0.95), "both groups")
})
