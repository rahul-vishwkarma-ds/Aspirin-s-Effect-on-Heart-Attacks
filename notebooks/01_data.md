# 1. The data



What is in the file, is it complete, and are the two groups comparable? The results are in
[`02_results.md`](02_results.md). This page is made from [`01_data.Rmd`](01_data.Rmd) by `Rscript scripts/render_notebooks.R`.


``` r
pkgload::load_all("..", quiet = TRUE)

data <- load_data(read_settings("paths")$data)
counts <- data_summary(data)
percent <- function(x, digits = 1) sprintf(paste0("%.", digits, "f %%"), 100 * x)
```

## Variables

One row per participant, 20,021 men. The assignment describes an unpublished study from 1993: one
tablet every two days for five years, aspirin or placebo, given out at random. It names no source, so none of this can be checked.


``` r
knitr::kable(head(data, 4))
```



| Id|Group   |HeartAttack |Smoker | Age|
|--:|:-------|:-----------|:------|---:|
|  1|Aspirin |No          |No     |  63|
|  2|Aspirin |No          |No     |  64|
|  3|Placebo |No          |No     |  61|
|  4|Placebo |No          |No     |  62|

| Column | Meaning | Values |
|---|---|---|
| `Id` | number of the participant | 1 to 20021 |
| `Group` | the tablet | Placebo, Aspirin |
| `HeartAttack` | heart attack during the study | No, Yes |
| `Smoker` | smoker | No, Yes |
| `Age` | age in years | 61 to 65 |

## Quality

`load_data()` stops if a value is missing or unknown, or if a participant appears twice. The file passes: 0 missing
values, 0 repeated numbers.

## Are the groups comparable?

If the tablets were given out at random, both groups should have about the same age and the same share of smokers.


``` r
balance <- data.frame(
  Group = levels(data$Group),
  Men = as.vector(table(data$Group)),
  Smokers = percent(unlist(counts$balance$smokers)[levels(data$Group)]),
  `Mean age` = sprintf("%.2f", tapply(data$Age, data$Group, mean)), check.names = FALSE)
knitr::kable(balance, row.names = FALSE, align = "lrrr")
```



|Group   |   Men| Smokers| Mean age|
|:-------|-----:|-------:|--------:|
|Placebo | 10034|  25.5 %|    63.01|
|Aspirin |  9987|  14.7 %|    63.01|

- **Age** matches (chi-squared test: p = 0.68).
- **Smoking does not**: the placebo group has far more smokers (p = 5e-81). Groups of this size
  that are formed at random practically never differ so much. So the description of the study and the data do not fit together.

This matters, because smokers have more heart attacks (next section). A direct comparison gives aspirin some credit that belongs to the
lower number of smokers. That is why the main result is adjusted for smoking.

## How many men had a heart attack?


``` r
rates <- function(name, parts) {
  data.frame(` ` = name, Level = names(parts), Men = sapply(parts, `[[`, "n"),
             `Heart attacks` = sapply(parts, `[[`, "attacks"), Share = percent(sapply(parts, `[[`, "rate"), 2), check.names = FALSE)
}
knitr::kable(rbind(rates("Group", counts$by_group), rates("Smoker", counts$by_smoking), rates("Age", counts$by_age)),
             row.names = FALSE, align = "llrrr")
```



|       |Level   |   Men| Heart attacks|  Share|
|:------|:-------|-----:|-------------:|------:|
|Group  |Placebo | 10034|           559| 5.57 %|
|Group  |Aspirin |  9987|           232| 2.32 %|
|Smoker |No      | 15992|           497| 3.11 %|
|Smoker |Yes     |  4029|           294| 7.30 %|
|Age    |61      |  3953|           157| 3.97 %|
|Age    |62      |  3991|           165| 4.13 %|
|Age    |63      |  3989|           160| 4.01 %|
|Age    |64      |  4107|           157| 3.82 %|
|Age    |65      |  3981|           152| 3.82 %|

- Smokers have 2.3 times the risk of non-smokers.
- Between 61 and 65 years, the share shows no sign of depending on age
  (chi-squared test: p = 0.94).


``` r
plot_rates(group_rates(data))
```

![Share of men with a heart attack in both groups, by smoking and by age](figures/01_data_rates-1.png)

In every part of the data, fewer men with aspirin had a heart attack.

## Limits of the data

- The source is unknown. The numbers are course data, not medical evidence.
- The groups differ in smoking, so they may also differ in things that were not recorded, for example blood pressure or diet.
- Only men aged 61 to 65.
- Nothing about side effects. Aspirin can cause bleeding, and without these data nobody can say whether taking it is worth it.
