# 2. Results



All tables and figures of the three runs, read from the records in
[`experiments/01_aspirin_effect`](../experiments/01_aspirin_effect/hypothesis.yaml). The data are described in [`01_data.md`](01_data.md).
This page is made from [`02_results.Rmd`](02_results.Rmd) by `Rscript scripts/render_notebooks.R`.


``` r
pkgload::load_all("..", quiet = TRUE)

folder <- file.path(read_settings("paths")$experiments, "01_aspirin_effect")
labels <- c(r01_adjusted_smoking = "**Adjusted for smoking (main result)**", r02_report = "Report of 2024, not adjusted",
            r03_adjusted_smoking_age = "Adjusted for smoking and age (check)")
runs <- lapply(names(labels), function(label) read_run(file.path(folder, label))$metrics)
names(runs) <- names(labels)
main <- runs$r01_adjusted_smoking

interval <- function(x, digits = 2) {
  number <- paste0("%.", digits, "f")
  sprintf(paste0(number, " (", number, " to ", number, ")"), x$estimate, x$low, x$high)
}
percent <- function(x, digits = 1) sprintf(paste0("%.", digits, "f %%"), 100 * x)
```

## The three runs


``` r
overview <- do.call(rbind, lapply(names(runs), function(label) {
  m <- runs[[label]]
  data.frame(Run = labels[[label]], `Risk ratio` = interval(m$risk_ratio), `Odds ratio` = interval(m$odds_ratio),
             `Risk with aspirin` = percent(m$risks$aspirin), `Risk with placebo` = percent(m$risks$placebo),
             `Needed to treat` = interval(m$risks$needed_to_treat, 0), p = sprintf("%.0e", m$test$p), check.names = FALSE)
}))
knitr::kable(overview, align = "lrrrrrr")
```



|Run                                    |          Risk ratio|          Odds ratio| Risk with aspirin| Risk with placebo| Needed to treat|     p|
|:--------------------------------------|-------------------:|-------------------:|-----------------:|-----------------:|---------------:|-----:|
|**Adjusted for smoking (main result)** | 0.46 (0.40 to 0.54)| 0.45 (0.38 to 0.52)|             2.5 %|             5.4 %|   35 (29 to 43)| 5e-25|
|Report of 2024, not adjusted           | 0.42 (0.36 to 0.48)| 0.40 (0.35 to 0.47)|             2.3 %|             5.6 %|   31 (26 to 37)| 4e-32|
|Adjusted for smoking and age (check)   | 0.46 (0.40 to 0.54)| 0.45 (0.38 to 0.52)|             2.5 %|             5.4 %|   35 (29 to 43)| 4e-25|

In brackets: 95 % confidence intervals.

- **Risk ratio**: risk with aspirin divided by risk with placebo. Below 1, aspirin is better. 0.46
  means a risk that is 54 % lower.
- **Odds ratio**: the same comparison with odds (men with a heart attack divided by men without). It is close to the risk ratio here,
  because heart attacks are rare.
- **Needed to treat**: how many men have to take aspirin for five years to avoid one heart attack.
- **p**: test of "aspirin makes no difference"; Mantel-Haenszel for the adjusted runs, Pearson's chi-squared test for the report.


``` r
plot_risk_ratios(summary_rows(main, runs$r02_report))
```

![Risk ratios with 95 % intervals](figures/02_results_risk_ratios-1.png)

## What "adjusted for smoking" means

No participant is changed or removed. The comparison is only made within smokers and within non-smokers, and the two results are then
put together. So a smoker is never compared with a non-smoker.

**Step 1: compare within each part.**


``` r
strata <- main$strata
knitr::kable(data.frame(
  Part = c("Non-smokers", "Smokers"),
  `Aspirin: attacks / men` = paste(strata$aspirin_attacks, "/", strata$aspirin_n),
  `Placebo: attacks / men` = paste(strata$placebo_attacks, "/", strata$placebo_n),
  `Risk with aspirin` = percent(strata$aspirin_risk, 2), `Risk with placebo` = percent(strata$placebo_risk, 2),
  `Risk ratio` = sprintf("%.2f (%.2f to %.2f)", strata$risk_ratio, strata$low, strata$high), check.names = FALSE), align = "lrrrrr")
```



|Part        | Aspirin: attacks / men| Placebo: attacks / men| Risk with aspirin| Risk with placebo|          Risk ratio|
|:-----------|----------------------:|----------------------:|-----------------:|-----------------:|-------------------:|
|Non-smokers |             157 / 8518|             340 / 7474|            1.84 %|            4.55 %| 0.41 (0.34 to 0.49)|
|Smokers     |              75 / 1469|             219 / 2560|            5.11 %|            8.55 %| 0.60 (0.46 to 0.77)|

**Step 2: use the same mixture of smokers and non-smokers for both groups.** Of all men, 20.1 %
smoke. With this share in both groups, the risks are:


``` r
men <- strata$aspirin_n + strata$placebo_n
share <- men / sum(men)
c(aspirin = sum(share * strata$aspirin_risk), placebo = sum(share * strata$placebo_risk))
```

```
   aspirin    placebo 
0.02499668 0.05355182 
```

These are the risks in the first table. The risk ratio after Mantel and Haenszel does the same with other weights, which are more exact
when some parts are small. So 0.464 is not exactly the quotient of the two risks
(0.467).

Without the adjustment, aspirin looks a little better, because fewer men in the aspirin group smoke:
0.42 instead of 0.46.

## Is the difference the same for smokers and non-smokers?

- **Relative to their risk**: smaller for smokers. The risk ratio is 0.60 for smokers and
  0.41 for non-smokers (test for equal ratios: p = 0.016).
- **Per 100 men**: about the same. Smokers have a higher risk, so with aspirin there were 3.4 fewer
  attacks per 100 smokers and 2.7 fewer per 100 non-smokers. This gap can be chance (test for equal
  differences: p = 0.38).

The adjusted risk ratio lies between both parts, closer to the non-smokers, because there are more of them.

## Does age change anything?

No. With smoking and age, the risk ratio is 0.463 instead of
0.464. The ten parts are small, so their own intervals are wide:


``` r
plot_risk_ratios(risk_ratio_rows(runs$r03_adjusted_smoking_age))
```

![Risk ratios for every combination of smoking and age](figures/02_results_strata-1.png)

## The result of the report

The report of 2024 compares the two groups directly. The run `r02_report` gives the same numbers from the raw file: risk ratio
0.417 (0.359 to 0.485), odds ratio 0.403 (0.345 to 0.471), chi-squared statistic
139.15.

## Is it worth taking aspirin?

The data answer only half of the question. If the difference comes from aspirin, about 35 men
have to take it for five years to avoid one heart attack. Whether that is worth it depends on the side effects, and these were not recorded.
