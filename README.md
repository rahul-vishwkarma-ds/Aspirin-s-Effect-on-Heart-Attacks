# Aspirin and Heart Attacks

Course project "Case Studies I", TU Dortmund University, summer term 2024.
Rahul Vishwkarma, Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab.

Do men who take an aspirin every two days have fewer heart attacks? The data have 20,021 men, about half with aspirin and half with a
placebo. The two groups are not comparable: far more men smoke in the placebo group, and smokers have more heart attacks. So this
project compares smokers with smokers and non-smokers with non-smokers. The difference between the groups gets a little smaller, but
it stays: the risk with aspirin is about half as high.

![Risk ratios with 95 % intervals](report/figures/risk_ratios.png)

**These are course data, not medical evidence.** The assignment describes them as an unpublished study from 1993 and names no source,
so they cannot be checked. This is not medical advice.

## Results

| Analysis | Risk ratio | Odds ratio | Risk with aspirin | Risk with placebo | Needed to treat |
|---|---|---|---|---|---|
| **Adjusted for smoking** | **0.46** (0.40 to 0.54) | 0.45 (0.38 to 0.52) | 2.50 % | 5.36 % | 35 (29 to 43) |
| Non-smokers only | 0.41 (0.34 to 0.49) | | 1.84 % | 4.55 % | |
| Smokers only | 0.60 (0.46 to 0.77) | | 5.11 % | 8.55 % | |
| *First report, not adjusted* | 0.42 (0.36 to 0.48) | 0.40 (0.35 to 0.47) | 2.32 % | 5.57 % | 31 (26 to 37) |

In brackets: 95 % confidence intervals. The risk ratio is the risk with aspirin divided by the risk with placebo; 1 means no difference.
"Needed to treat" is the number of men who have to take aspirin for five years to avoid one heart attack.

- **Men with aspirin had fewer heart attacks, also when smoking is taken into account.** The adjusted risk ratio of 0.46 means a risk
  that is 54 % lower (Mantel-Haenszel test: p = 5e-25).
- **"Adjusted for smoking" does not change the data.** No participant is removed. The risk ratio is calculated for smokers and for
  non-smokers, and the two are combined into one ([step by step](notebooks/02_results.md#what-adjusted-for-smoking-means)).
  Non-smokers count more, because there are more of them.
- **The adjustment is needed.** 14.7 % of the aspirin group smoke, but 25.5 % of the placebo group, and smokers have 2.3 times the
  risk of non-smokers. A direct comparison counts this as an effect of aspirin.
- **Relative to their risk, the difference is smaller for smokers; per 100 men, it is about the same.** The risk ratios 0.60 and 0.41
  differ (p = 0.016). But smokers start from a higher risk: with aspirin there were 3.4 fewer attacks per 100 smokers and 2.7 fewer per
  100 non-smokers. This gap can be chance (p = 0.38).
- **Age changes nothing.** Adjusted for smoking and age, the risk ratio is 0.463 instead of 0.464.

![Share of men with a heart attack in each group](report/figures/rates.png)

**Is it worth taking aspirin?** This was the question of the assignment, and the data answer only half of it. If the difference comes
from aspirin, about 35 men have to take it for five years to avoid one heart attack. Aspirin can also cause bleeding, and side effects
were not recorded.

**What the data cannot show.** Groups that are formed at random practically never differ so much in smoking (p = 5e-81). So the groups
may also differ in things that were not recorded, such as blood pressure or diet, and no adjustment can correct that. All men are
between 61 and 65 years old.

On two pages: [report on this analysis](report/01_aspirin_effect/01_aspirin_effect_report.pdf)
([Markdown](report/01_aspirin_effect/01_aspirin_effect_report.md)).
All tables and figures: [`notebooks/01_data.md`](notebooks/01_data.md) and [`notebooks/02_results.md`](notebooks/02_results.md).

### Changes since the first report

The [first report](archive/output/Report_Project_3_Contingency_Tables_Final.pdf) and the original code are in
[`archive/`](archive/README.md). Its main numbers are right and are reproduced here by tests: risk ratio 0.417, odds ratio 0.403,
chi-squared statistic 139.15. Nine things were wrong or missing:

1. **The groups are not comparable**, see above. The report does not mention it. The adjusted result is new.
2. **The rates by smoking were wrong**: 7.87 % and 3.29 %. Right are 7.30 % for smokers and 3.11 % for non-smokers. The 7.87 % come
   from dividing by the smokers without a heart attack instead of all smokers.
3. **The risk ratio had the interval of the odds ratio** in the text, 0.345 to 0.471. Right is 0.359 to 0.485, as in Table 2 of the report.
4. **The table of aspirin and heart attacks was missing**; a table of smoking and heart attacks stood in its place.
5. **The bar charts showed shares of all participants**, so the groups could not be compared by eye. Now they show the rate in each group.
6. **That age has no influence was not tested.** The test agrees (p = 0.94).
7. **The confidence interval was explained as a range that holds the true value with a probability of 95 %.** The 95 % belong to the
   method: it gives an interval with the true value in 95 % of repeated studies.
8. **The question whether aspirin is worth it was not answered**, see above.
9. **The notebook stopped with an error** in the part on smoking, because of a wrong name.

## Method

| Step | Choice | Where |
|---|---|---|
| Data | 20,021 men, checked for missing values, unknown values and repeated participants | `R/data.R` |
| Balance | smoking and age compared between the groups, chi-squared tests | `R/data.R` |
| Main result | risk ratio and odds ratio of Mantel and Haenszel, with the intervals of Greenland and Robins (1985) and of Robins, Breslow and Greenland (1986) | `R/association.R` |
| Risks | as if both groups had the same share of smokers, that of all men | `R/association.R` |
| Test | Mantel-Haenszel, two-sided, limit 0.05; for the first report Pearson's chi-squared test | `configs/analysis.yaml` |
| Check | the same, adjusted for smoking and age | `experiments/01_aspirin_effect/` |

All results were known when the plan of the runs was written. This is a corrected analysis, not a prediction.

## Setup

R 4.3 or newer, with the exact package versions of the results. Start R in the project folder; the first start installs `renv`:

```bash
Rscript -e 'renv::restore()'
```

## Use the functions

```r
pkgload::load_all()

result <- analyze(load_data(), read_settings("analysis"))
result$risk_ratio   # 0.464, 0.399 to 0.539
result$strata       # non-smokers and smokers
```

## Reproduce

```bash
# all three runs again, into a new folder (seconds)
Rscript scripts/run_hypothesis.R experiments/01_aspirin_effect --out repeat

# one analysis with other settings
Rscript scripts/analyze.R --name only_age --set "adjust_for=[Age]"

# figures, notebooks and report from the records of the runs (the PDF needs pdflatex)
Rscript scripts/make_figures.R
Rscript scripts/render_notebooks.R
Rscript scripts/make_report.R
```

`run_hypothesis.R` skips finished runs and stops if existing results were made with other settings or data than the plan. Every run
folder holds its settings, metrics, figure, git commit and package versions.

## Repository

```
R/                the package aspirinrisk
  config.R          YAML files <-> read-only settings
  data.R            raw file -> checked table; counts per group; balance
  association.R     risk ratio, odds ratio, risks, tests; adjusted by strata
  experiments.R     plan, runs, records
  plotting.R        all figures
  report.R          text and tables of the report
configs/          paths and default settings of the analysis
scripts/          run_hypothesis.R (all runs), analyze.R (one run), make_figures.R, render_notebooks.R, make_report.R
experiments/      one folder per plan (hypothesis.yaml), one run folder per analysis
notebooks/        01 data, 02 results: source (.Rmd) and page (.md)
tests/            unit tests; regression tests against the first report
data/raw/         the data and their description
docs/             the assignment; the guidelines of the department for reports
report/           one short report per experiment; figures/: the figures of this page and the report
archive/          the original analysis and report
```

A variant is a change on the command line or in a plan, not a new file: `--set KEY=VALUE`.

## Tests

```bash
Rscript -e 'testthat::test_local()'
```

The tests take a few seconds. They compare the package with the tables of the first report, with an example calculated by hand, and with
an example in which the adjustment reverses the effect. They also check that the report is made from the records, and that the numbers of
the results above are in it.

## Credits

Course: Prof. Dr. Paul Bürkner, Dr. Daniel Habermann and Lars Kühmichel, TU Dortmund University. They provided the task and the data.
