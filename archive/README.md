# Archive

The original project of the course Case Studies I (May 2024) and its first clean-up (September 2026). Nothing here is needed to
use the project; the regression tests compare the package with the numbers of the report.

| File | What it is |
|---|---|
| `output/Report_Project_3_Contingency_Tables_Final.pdf` | The report that was handed in |
| `manuscript/` | Its LaTeX source |
| `Rmd/exploratory_analysis.Rmd` | The notebook of the report |
| `R/`, `scripts/`, `output/figures/` | The analysis as a script, with its figures (September 2026) |
| `cleaned_aspirin_data.csv` | The data without the column `Id` and with other names for columns and values, otherwise the same |
| `dataset_description.md`, `README_original.md` | The first descriptions of the data and the repository |

The scripts look for the data in `data/raw_data/`; the file is now in `data/raw/`.

## What is wrong or missing in the report

1. **The two groups are not comparable.** 14.7 % of the aspirin group smoke, but 25.5 % of the placebo group. Smokers have more
   heart attacks, so a part of the difference comes from smoking. The report does not mention this.
2. **The rates for smokers and non-smokers are wrong**: 7.87 % and 3.29 % instead of 7.30 % and 3.11 %. The 7.87 % is 294 / 3735,
   divided by the smokers without a heart attack.
3. **The text gives the interval of the odds ratio, 0.345 to 0.471, for the risk ratio.** Table 2 is right: 0.359 to 0.485.
4. **The table of aspirin and heart attacks is missing.** Table 5 shows smoking and heart attacks, but the text uses it for the
   test of aspirin.
5. **The bar charts show shares of all participants**, so the rates of the groups cannot be compared by eye.
6. **That age has no influence was written without a test.** The test agrees (p = 0.94).
7. **The confidence interval is explained as a range that holds the true value with a probability of 95 %.** The 95 % belong to the
   method: it gives an interval with the true value in 95 % of repeated studies.
8. **The question of the assignment, whether it is worth taking aspirin, is not answered.**
9. The notebook stops at the risk ratio for smoking, because it uses a table with a wrong name (`table.smoker`).
