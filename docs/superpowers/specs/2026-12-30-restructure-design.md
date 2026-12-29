# Restructure of Aspirin's Effect on Heart Attacks: design

Date: 2026-12-30. Branch: `restructure`. Status: waiting for the owner's approval.

Items marked **(my call)** were decided by Claude while writing, not by the owner.

## Intent

The repository holds a finished course project (Case Studies I, TU Dortmund, May 2024): does taking aspirin regularly
prevent heart attacks? The report compares the two groups directly, although they differ in smoking. The owner wants the
structure of `Surrogate-Modeling` and `Estimating-Cosmological-Parameters`, following the report and the assignment.

Readers: people who browse the owner's GitHub profile. They should see within a minute what was done and what came out,
and be able to run it.

## Goals

1. Same structure and conventions as the sister projects, in R and in a size that fits a small analysis.
2. Main result adjusted for smoking. The report's result is a second block in every table.
3. The report's numbers are reproduced from the raw data, by tests. What was wrong in its text is corrected.
4. Every number in README and report comes from a record that a script wrote. One command repeats everything.

## Non-goals

- Other data, a model that predicts heart attacks, medical advice, a new long course report, a portfolio page.
- Changes to `main`, pushing, rewriting the history. The owner decides on pushing and merging.

## Anti-goals

- Presenting the data as medical evidence, or the adjusted result as free of bias.
- More machinery than the analysis needs.

## Decided by the owner (2026-12-30)

- The main result is adjusted for smoking; smokers and non-smokers are also shown separately.
- The report's unadjusted result stays as a second block.
- The owner is not sure whether the data are real. The README calls them course data, described as an unpublished study from
  1993 whose source cannot be checked, and says that it is not medical advice.
- There are no slides or notes of this course. Sources are the report, the assignment and the department's guidelines for
  reports (Case Studies II).
- Audience is GitHub only.

## What is wrong or missing in the report

1. **The groups are not comparable.** 14.7 % of the aspirin group smoke, 25.5 % of the placebo group. Random allocation, as
   the assignment describes it, would practically never give this (chi-squared test: p = 7e-81). The report does not mention it.
2. **The rates by smoking are wrong**: 7.87 % and 3.29 % instead of 7.30 % and 3.11 %. 7.87 % is 294 / 3735, divided by the
   smokers *without* a heart attack.
3. **The text gives the interval of the odds ratio, [0.345, 0.471], for the risk ratio.** Its Table 2 is right: [0.359, 0.485].
4. **The table of group and heart attack is missing.** Table 5 shows smoking and heart attack, but the text uses it for the
   test of aspirin.
5. **The bar charts show shares of all participants**, so the rates of two groups cannot be compared by eye.
6. **"Age does not significantly influence heart attack rates" was never tested.** It holds (p = 0.94).
7. **The confidence interval is explained as a 95 % probability** for the true value.
8. **The question of the assignment, whether it is worth taking aspirin, is not answered.** This needs the absolute risk,
   and data on side effects, which do not exist here.
9. The notebook stops at the risk ratio for smoking, because it uses a table with a wrong name (`table.smoker`).

## Feasibility: checked

Run in throwaway scripts on 2026-12-30, from the raw file. So the results were known before the plan was written; the plan
says so. One formula (Mantel-Haenszel) gives all three runs. Without strata it equals the report's formula.

| Run | Risk ratio | Odds ratio | Risk with / without aspirin | Needed to treat |
|---|---|---|---|---|
| **adjusted for smoking (main)** | **0.464** [0.399, 0.539] | 0.448 [0.383, 0.524] | 2.50 % / 5.36 % | 35 |
| report, unadjusted | 0.417 [0.359, 0.485] | 0.403 [0.345, 0.471] | 2.32 % / 5.57 % | 31 |
| adjusted for smoking and age (check) | 0.463 [0.399, 0.538] | 0.448 [0.383, 0.524] | 2.50 % / 5.36 % | 35 |

"Needed to treat" is the number of men who take aspirin for five years for one heart attack less. Main run: 95 % interval 29
to 43.

The effect differs between the strata (p = 0.016): risk ratio 0.405 [0.336, 0.488] for non-smokers and 0.597 [0.463, 0.770]
for smokers. In absolute numbers smokers gain more, 3.4 against 2.7 percentage points. The README shows both.

## Approaches

| | What | Trade-off |
|---|---|---|
| **A (chosen)** | Structure of the sister projects, as an R package that works by itself | Matches the other repositories; some helper code is repeated in the three course projects |
| B | Helper code in a fourth repository | No repetition, but nobody can run one project by itself |
| C | Functions, one script, results and tests | Quickest to read, does not match |

The owner asked for the structure of the sister projects and was told that A is used unless they object. Staying in R is
**(my call)**: the original is in R, and so is the restructure of the crime project.

## Structure

```
README.md  DESCRIPTION  NAMESPACE  renv.lock  .Rbuildignore  .gitignore  *.Rproj
R/                    the package aspirinrisk
  config.R              YAML files <-> checked settings; paths; KEY=VALUE changes
  data.R                raw file -> checked table; balance of the groups
  association.R         risk ratio, odds ratio, risk difference; adjusted by strata; tests
  experiments.R         plan, run, records
  plotting.R            all figures
configs/              paths.yaml, analysis.yaml
scripts/              analyze.R (one run), run_hypothesis.R (all), make_report.R
experiments/01_aspirin_effect/
  hypothesis.yaml  r01_adjusted_smoking/  r02_report/  r03_adjusted_smoking_age/
data/raw/             Aspirin.csv, README (columns, origin, flaws)
notebooks/            01_data.Rmd, 02_results.Rmd, each with its rendered .md
tests/testthat/       unit and regression tests
report/               01_aspirin_effect/ (two pages: md, tex, pdf), figures/
docs/                 assignment.pdf, Guidelines_for_reports.pdf
archive/              the original project, with a README
```

There is no processed copy of the data **(my call)**: reading the file only renames one column.

## Behaviour

**Data.** `data.R` stops if a value is missing or unknown, or an ID appears twice. The balance table compares smoking and age
between the groups.

**Analysis.** One setting, `adjust_for`, makes the three runs: `[Smoker]`, `[]`, `[Smoker, Age]`. Every run gives:

- risk ratio and odds ratio after Mantel-Haenszel, with 95 % intervals;
- the risks with and without aspirin, standardized to all participants, their difference and the number needed to treat;
- the test: Mantel-Haenszel, or Pearson's chi-squared test for the report's run;
- the same numbers per stratum, and a test whether the risk ratio is equal in all strata.

Statement of the plan: "Men who take aspirin have a lower risk of a heart attack than men who take a placebo, also when
smoking is taken into account." The adjusted run decides, two-sided, limit 0.05 as in the report.

**Records.** Every run folder holds its settings, metrics, figure, git commit and package versions. `run_hypothesis.R` skips
finished runs and stops if existing results were made with other settings; `--dry-run` and `--out` as in the sister projects.

**Figures (my call).** One main figure: risk ratios with intervals for the adjusted result, the report, smokers and
non-smokers. One of the rates within each group, by smoking and by age, with the same axis.

**Packages.** ggplot2, yaml, jsonlite, knitr, testthat, with exact versions in `renv.lock`. They go into a library of the
project, not into the system. `epitools` and `dplyr` are no longer needed; the tests compare with the values of the report.

## README and report

Same order as the sister projects: one paragraph, one figure, results table, what the results mean, "Changes since the
report", method, setup, reproduce, repository tree, tests, credits. The two-page report has the house style.

Next to the results stand the limits: the source of the data cannot be checked; the groups differ in smoking and may differ in
things that were not recorded; only men aged 61 to 65; nothing about side effects, so the data cannot say whether aspirin is
worth taking.

Credits **(my call)**: report by Rahul Vishwkarma; group members Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab,
as on the title page; lecturers Prof. Dr. Paul Bürkner, Dr. Daniel Habermann and Lars Kühmichel.

## Archive

Moved with `git mv`: `Rmd/`, `R/`, `scripts/`, `manuscript/`, `output/`, `data/metadata/`, the cleaned data file and the old
README (as `README_original.md`). `archive/README.md` lists the files and the errors above.

Removed **(needs the owner's approval)**: the two folders that git does not track, `analysis/` and `reports/`. All their files
are in the git history. The report and assignment are second copies, the notebook differs from the one in `Rmd/` only in the
path of the data and line endings, and `project_2_eng.pdf` is the assignment of the ants project.

## Tests

- Regression, against the report: Tables 2 to 5, both intervals to all printed digits, chi-squared 139.15, 20,021 participants.
- Unit: a small table calculated by hand; adjusted by nothing equals the plain formula; a made-up example where the
  adjustment reverses the effect; wrong data and wrong settings stop; finished runs are skipped.

## Done when

- All tests pass in a fresh library from `renv.lock`.
- `run_hypothesis.R --out <new folder>` gives the committed metrics again.
- Both notebooks run from top to bottom.
- Every number in README and report is in a committed record.
- `git status` is clean, `main` is unchanged, nothing is pushed.

## Left to the builder

Names inside the modules, plot styling, order of the commits. This file and the plan are working notes; the last commit
removes them, as in the sister projects.
