# association.R
# =============
# How strongly are aspirin and heart attacks connected, if smokers are compared with smokers only?
#
#     result <- analyze(load_data(), read_settings("analysis"))
#     result$risk_ratio                     # estimate, low, high
#     result$strata                         # the same for smokers and non-smokers
#
# All measures start from the counts of strata_table(). With one stratum they are the plain formulas of the first
# report, with several strata the weighted averages of Mantel and Haenszel:
#
#   risk ratio     variance of Greenland and Robins (1985), Biometrics 41, 55-68
#   odds ratio     variance of Robins, Breslow and Greenland (1986), Biometrics 42, 311-323
#   risks          every stratum weighted with all its participants
#
# Strata with only one of the two groups cannot be compared and are left out.

#' The whole analysis of one data set with one set of settings.
analyze <- function(data, settings) {
  strata <- strata_table(data, settings$adjust_for)
  analyze_strata(strata, settings$test, settings$alpha, settings$level)
}

analyze_strata <- function(strata, test, alpha, level) {
  usable <- comparable(strata)
  if (nrow(usable) == 0) stop("no stratum has participants in both groups", call. = FALSE)
  if (sum(usable$aspirin_attacks) == 0 || sum(usable$placebo_attacks) == 0) {
    stop("no heart attacks in one of the groups: there is no ratio", call. = FALSE)
  }
  test_result <- association_test(strata, test)
  list(
    risk_ratio = risk_ratio(strata, level),
    odds_ratio = odds_ratio(strata, level),
    risks = standardized_risks(strata, level),
    test = c(list(name = test), test_result),
    significant = test_result$p < alpha,
    homogeneity = homogeneity_test(strata),
    homogeneity_difference = homogeneity_test(strata, "difference"),
    strata = cbind(strata, own_ratios(strata, level))
  )
}

comparable <- function(strata) strata[strata$aspirin_n > 0 & strata$placebo_n > 0, ]

z_value <- function(level) stats::qnorm(1 - (1 - level) / 2)

#' estimate, low and high of a ratio, from the variance of its logarithm
ratio_interval <- function(estimate, variance, level) {
  width <- z_value(level) * sqrt(variance)
  list(estimate = estimate, low = estimate * exp(-width), high = estimate * exp(width))
}

#' Risk with aspirin divided by risk with placebo.
risk_ratio <- function(strata, level) {
  s <- comparable(strata)
  a <- s$aspirin_attacks
  b <- s$placebo_attacks
  n <- s$aspirin_n + s$placebo_n
  with_aspirin <- sum(a * s$placebo_n / n)
  with_placebo <- sum(b * s$aspirin_n / n)
  variance <- sum((s$aspirin_n * s$placebo_n * (a + b) - a * b * n) / n^2) / (with_aspirin * with_placebo)
  ratio_interval(with_aspirin / with_placebo, variance, level)
}

#' Odds with aspirin divided by odds with placebo.
odds_ratio <- function(strata, level) {
  s <- comparable(strata)
  a <- s$aspirin_attacks
  b <- s$placebo_attacks
  a_none <- s$aspirin_n - a
  b_none <- s$placebo_n - b
  n <- s$aspirin_n + s$placebo_n
  r <- a * b_none / n
  q <- b * a_none / n
  agree <- (a + b_none) / n
  differ <- (b + a_none) / n
  variance <- sum(agree * r) / (2 * sum(r)^2) + sum(agree * q + differ * r) / (2 * sum(r) * sum(q)) +
    sum(differ * q) / (2 * sum(q)^2)
  ratio_interval(sum(r) / sum(q), variance, level)
}

#' The risks if both groups had the same mixture of strata, namely that of all participants; their difference; and
#' how many people have to take aspirin to avoid one heart attack. That number has no interval if the difference may
#' be zero, and does not exist if the risk is not lower with aspirin.
standardized_risks <- function(strata, level) {
  s <- comparable(strata)
  weight <- (s$aspirin_n + s$placebo_n) / sum(s$aspirin_n + s$placebo_n)
  p1 <- s$aspirin_attacks / s$aspirin_n
  p0 <- s$placebo_attacks / s$placebo_n
  difference <- sum(weight * (p0 - p1))
  se <- sqrt(sum(weight^2 * (p1 * (1 - p1) / s$aspirin_n + p0 * (1 - p0) / s$placebo_n)))
  low <- difference - z_value(level) * se
  high <- difference + z_value(level) * se
  clear <- low > 0
  list(
    aspirin = sum(weight * p1),
    placebo = sum(weight * p0),
    difference = list(estimate = difference, low = low, high = high),
    needed_to_treat = list(estimate = if (difference > 0) 1 / difference else NA_real_,
                           low = if (clear) 1 / high else NA_real_, high = if (clear) 1 / low else NA_real_)
  )
}

#' Do the groups differ? mantel_haenszel: within the strata; pearson: all participants together.
association_test <- function(strata, test) {
  s <- comparable(strata)
  attacks <- s$aspirin_attacks + s$placebo_attacks
  n <- s$aspirin_n + s$placebo_n
  if (test == "pearson") {
    a <- sum(s$aspirin_attacks)
    b <- sum(s$placebo_attacks)
    table <- rbind(c(a, sum(s$aspirin_n) - a), c(b, sum(s$placebo_n) - b))
    result <- stats::chisq.test(table, correct = FALSE)
    return(list(statistic = unname(result$statistic), df = unname(result$parameter), p = result$p.value))
  }
  expected <- s$aspirin_n * attacks / n
  variance <- s$aspirin_n * s$placebo_n * attacks * (n - attacks) / (n^2 * (n - 1))
  statistic <- sum(s$aspirin_attacks - expected)^2 / sum(variance)
  list(statistic = statistic, df = 1, p = stats::pchisq(statistic, 1, lower.tail = FALSE))
}

#' Is the effect the same in all strata: the risk ratio, or the difference of the risks? NULL if fewer than two strata
#' have attacks in both groups.
homogeneity_test <- function(strata, measure = c("ratio", "difference")) {
  measure <- match.arg(measure)
  s <- strata[strata$aspirin_attacks > 0 & strata$placebo_attacks > 0, ]
  if (nrow(s) < 2) return(NULL)
  p1 <- s$aspirin_attacks / s$aspirin_n
  p0 <- s$placebo_attacks / s$placebo_n
  if (measure == "ratio") {
    value <- log(p1 / p0)
    weight <- 1 / (1 / s$aspirin_attacks - 1 / s$aspirin_n + 1 / s$placebo_attacks - 1 / s$placebo_n)
  } else {
    value <- p0 - p1
    weight <- 1 / (p1 * (1 - p1) / s$aspirin_n + p0 * (1 - p0) / s$placebo_n)
  }
  statistic <- sum(weight * (value - sum(weight * value) / sum(weight))^2)
  df <- nrow(s) - 1
  list(statistic = statistic, df = df, p = stats::pchisq(statistic, df, lower.tail = FALSE))
}

#' Risks, risk ratio and difference of every stratum by itself; NA where there is no ratio.
own_ratios <- function(strata, level) {
  rows <- lapply(seq_len(nrow(strata)), function(i) {
    s <- strata[i, ]
    p1 <- if (s$aspirin_n > 0) s$aspirin_attacks / s$aspirin_n else NA_real_
    p0 <- if (s$placebo_n > 0) s$placebo_attacks / s$placebo_n else NA_real_
    has_ratio <- s$aspirin_attacks > 0 && s$placebo_attacks > 0
    ratio <- if (has_ratio) risk_ratio(s, level) else list(estimate = NA_real_, low = NA_real_, high = NA_real_)
    data.frame(aspirin_risk = p1, placebo_risk = p0, difference = p0 - p1,
               risk_ratio = ratio$estimate, low = ratio$low, high = ratio$high)
  })
  do.call(rbind, rows)
}
