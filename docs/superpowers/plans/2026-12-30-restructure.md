# Restructure Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the repository into the R package `aspirinrisk` with the structure of the sister projects, with the result adjusted
for smoking as the main result and the original project in `archive/`.

**Architecture:** Raw file -> checked table (`data.R`) -> counts per stratum -> Mantel-Haenszel measures (`association.R`) -> records
(`experiments.R`). One formula makes all runs; only `adjust_for` differs. Thin scripts around it, one plan, one folder per run.

**Tech Stack:** R 4.3.3, ggplot2, yaml, jsonlite, knitr, testthat, pkgload, renv; pdflatex.

**Spec:** `docs/superpowers/specs/2026-12-30-restructure-design.md`

## Global Constraints

- Only branch `restructure`; `main` stays as it is; nothing is pushed.
- Package versions: Posit Package Manager snapshot 2026-12-29, fixed in `renv.lock`. No `epitools`, no `dplyr`.
- Names as in the crime project: `project_root`, `read_settings`, `write_settings`, `parse_changes`.
- Conventions of `../Surrogate-Modeling`: header comment with usage in every file, lines up to 110 characters, plain English.
- Limit 0.05, two-sided; intervals 95 %. The adjusted run decides.
- No matriculation number outside `archive/`. The README calls the data course data whose source cannot be checked; no medical advice.
- Every number in README and report comes from a committed record.

## Review Focus

- The data file was saved again by a spreadsheet (commas, renamed columns): stop and name the missing columns (Task 2).
- `--set adjust_for=Smoking` or another unknown column: stop and name the possible ones (Task 2).
- A stratum has no heart attacks or only one group: its own ratio is missing, the adjusted one still works (Task 3).
- The difference is not significant: no interval for the number needed to treat, because it would run through infinity (Task 3).
- A run was stopped halfway: the folder counts as not finished, and the run is repeated (Task 4).

---

### Task 1: Archive, package, settings

**Files:** move to `archive/`: `Rmd/`, `R/`, `scripts/`, `manuscript/`, `output/`, `data/metadata/dataset_description.md`,
`data/processed_data/cleaned_aspirin_data.csv`, `README.md` (as `README_original.md`). `data/raw_data/Aspirin.csv` -> `data/raw/`;
`references/assignment_prompt.pdf` -> `docs/assignment.pdf`; `Guidelines_for_reports.pdf` from `../Decoding-Spotify/docs/`. Create
`archive/README.md`, `DESCRIPTION`, `NAMESPACE`, `.Rbuildignore`, `.gitignore`, `.Rprofile`, `renv.lock`, `R/config.R`,
`configs/{paths,analysis}.yaml`, `tests/testthat.R`, `tests/testthat/test-config.R`.

**Produces:** `project_root()` (folder with `DESCRIPTION`, searched upwards); `read_settings(section, changes = list(), path = NULL) ->
settings` (class `settings`, read-only); `write_settings(settings, path)`; `parse_changes(c("KEY=VALUE")) -> list`.

- [ ] Check with `git hash-object` that every file in `analysis/` and `reports/` is in the history; then delete the two folders
- [ ] `git mv` everything; commit alone, so that git shows pure renames; `archive/README.md` with files and errors (spec)
- [ ] Settings: `paths`: `data: data/raw/Aspirin.csv`, `experiments: experiments`, `figures: report/figures`; `analysis`: `adjust_for:
  [Smoker]`, `test: mantel_haenszel` (or `pearson`), `alpha: 0.05`, `level: 0.95`
- [ ] Tests: YAML round trip, also for an empty `adjust_for`; unknown and missing keys stop and are named; `parse_changes("alpha=0.01")$alpha
  == 0.01`; `parse_changes("adjust_for=[]")` gives an empty character vector; `"alpha"` without `=` stops; assigning to settings stops
- [ ] `renv` library from the snapshot; tests pass; commit

### Task 2: Data

**Files:** `R/data.R`, `data/raw/README.md`, `tests/testthat/test-data.R`.

**Produces:** `load_data(path = NULL) -> data.frame[Id, Group, HeartAttack, Smoker, Age]`, factors `Group` (Placebo, Aspirin), `HeartAttack`
and `Smoker` (No, Yes), integer `Age`; `strata_table(data, adjust_for) -> data.frame[stratum, aspirin_attacks, aspirin_n,
placebo_attacks, placebo_n]`; `data_summary(data) -> list(participants, attacks, by_group, by_smoking, by_age, balance)`, where
`by_*` have `n, attacks, rate` per level and `balance` has the smokers' shares per group and the p-values for smoking and age.

- [ ] Tests, real file: 20,021 rows; 232 of 9,987 and 559 of 10,034; smokers 1,469 and 2,560; rates 0.0311 and 0.0730; `balance` p for
  smoking < 1e-80 and for age 0.677; heart attack against age p = 0.944
- [ ] Tests, wrong files: comma as separator, missing column, unknown value, empty cell, repeated ID: each stops with column or ID in the
  message; `strata_table(data, "Smoking")` stops and names `Smoker, Age`
- [ ] Implement; tests pass; commit

### Task 3: Measures of association

**Files:** `R/association.R`, `tests/testthat/{test-association,test-original-report}.R`.

**Produces:** `risk_ratio(strata, level)`, `odds_ratio(strata, level)` -> `list(estimate, low, high)`; `standardized_risks(strata, level) ->
list(aspirin, placebo, difference, needed_to_treat)`; `association_test(strata, test)`, `homogeneity_test(strata)` -> `list(statistic, df,
p)`; `analyze(data, settings) -> list` with all of them, `strata` (counts and own ratios) and `significant`.

- Risk ratio: Mantel-Haenszel, variance of Greenland and Robins (1985). Odds ratio: Mantel-Haenszel, variance of Robins, Breslow and
  Greenland (1986). Risks: weighted with the size of the strata. Homogeneity: weighted squared distance of the log risk ratios.
- Counts are converted to double: `mantelhaen.test` overflows with integers of this size.

- [ ] Tests, by hand: 10/100 against 20/100 gives RR 0.5, difference 0.10, needed to treat 10; one stratum gives the plain formulas; two
  strata where the unadjusted ratio is above 1 and both strata are 0.5 give 0.5; odds ratio, interval and test equal `mantelhaen.test`
- [ ] Tests, edge cases: stratum without attacks or with one group -> own ratio `NA`, adjusted ratio finite; no significant difference ->
  `needed_to_treat$low` and `$high` are `NA`; no attacks at all -> stop
- [ ] Regression, unadjusted: 0.41698 [0.358704, 0.4847237]; 0.4031142 [0.3450062, 0.4710091]; chi-squared 139.15; the counts of table 5
- [ ] Regression, adjusted: values of the spec table (risk ratio 0.464 [0.399, 0.539], needed to treat 35 [29, 43], homogeneity 0.016)
- [ ] Implement; tests pass; commit

### Task 4: Plan, runs, scripts

**Files:** `R/experiments.R`, `scripts/{analyze,run_hypothesis}.R`, `experiments/01_aspirin_effect/hypothesis.yaml`,
`tests/testthat/test-experiments.R`.

**Produces:** `read_plan(folder) -> list(folder, statement, runs)`; `run_analysis(folder, settings) -> metrics`; `read_run(folder) ->
list(settings, metrics, info)`; `is_finished(folder)`; `check_run(folder, settings)`; `next_run_folder(base, name)`.

- Run folder: `analysis.yaml`, `metrics.json`, `risk_ratios.png`, `run_info.json` (time, data file with MD5, git commit with `-dirty`,
  versions). `run_info.json` is written last: with it, a run is finished. Plan folder: `data_summary.json`, by `run_hypothesis.R`.
- Runs: `r01_adjusted_smoking: {adjust_for: [Smoker]}`, `r02_report: {adjust_for: [], test: pearson}`, `r03_adjusted_smoking_age:
  {adjust_for: [Smoker, Age]}`. The plan says that the results were known when it was written.

- [ ] Tests in a temporary folder: all three runs finish; a second call changes no file; other settings stop with key and both values; a folder
  without `run_info.json` is run again; `--dry-run` writes nothing; a label like `adjusted` stops
- [ ] Implement; run the plan; tests pass; commit code first, then the results, so that the records name a clean commit

### Task 5: Figures and notebooks

**Files:** `R/plotting.R`, `notebooks/{01_data,02_results}.Rmd` with `.md` and `figures/`, `report/figures/{risk_ratios,rates}.png`,
`scripts/make_figures.R`.

**Produces:** `plot_risk_ratios(rows)` with `rows` = data.frame[label, estimate, low, high, main]; `plot_rates(data)`: share with a heart
attack within each group, by smoking and by age, same axis.

- [ ] Use the `dataviz` skill for the design; look at every image after rendering
- [ ] `01_data`: variables, quality, balance, rates, limits (order of the guidelines). `02_results`: tables and figures from the records
- [ ] `knitr::knit` runs both from top to bottom; commit

### Task 6: Report and README

**Files:** `R/report.R`, `scripts/make_report.R`, `report/01_aspirin_effect/01_aspirin_effect_report.{md,tex,pdf}`, `README.md`,
`tests/testthat/test-report.R`.

- [ ] Two pages in the house style: question, data, result table (main, report, check), findings; page 2: smokers and non-smokers, what
  changed since the report, limits, sources. Text answers "is it worth it?" as far as the data allow
- [ ] README in the order of the sister projects, with the nine corrections under "Changes since the report"
- [ ] Tests: the text made from the records equals the committed `.md`; every number with a decimal point in the results section of the README
  is in the generated report or the records
- [ ] Look at both PDF pages; commit

### Task 7: Final check

- [ ] Clone the branch into a new folder, `renv::restore()`, all tests, `run_hypothesis.R --out`, metrics equal, both notebooks
- [ ] Fresh reviewer on the whole branch; fix what is right
- [ ] Remove `docs/superpowers/`; `git status` clean; `main` unchanged; nothing pushed
