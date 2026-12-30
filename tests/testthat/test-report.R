# The report is made from the records, and the README has no number that is not in it.

report_file <- function(ending) {
  file.path(project_root(), "report/01_aspirin_effect", paste0("01_aspirin_effect_report.", ending))
}
read_text <- function(path) paste(readLines(path, encoding = "UTF-8"), collapse = "\n")
experiment <- file.path(read_settings("paths")$experiments, "01_aspirin_effect")

test_that("plain text becomes LaTeX", {
  expect_equal(to_tex("**a** 5 %"), "\\textbf{a} 5\\,\\%")
  expect_equal(to_tex("p = 5e-25"), "p~=~$5\\cdot10^{-25}$")
  expect_equal(to_tex("A & B"), "A \\& B")
})

test_that("a block looks the same in both formats", {
  table <- block_table(c("Run", "Risk"), list(c("main", "2.5 %")), note = "A note.")
  expect_equal(as_markdown(list(table)), "| Run | Risk |\n| --- | ---: |\n| main | 2.5 % |\n\nA note.\n")
  expect_match(as_latex(list(table)), "main & 2.5\\,\\% \\\\", fixed = TRUE)
  findings <- block_findings(list(c("Title.", "Text.")))
  expect_equal(as_markdown(list(findings)), "**Title.** Text.\n")
})

test_that("the committed report is made from the committed records", {
  blocks <- report_blocks(experiment)
  expect_equal(paste0(read_text(report_file("md")), "\n"), as_markdown(blocks))
  expect_equal(paste0(read_text(report_file("tex")), "\n"), as_latex(blocks))
})

test_that("every number with a decimal point in the results of the README is in the report", {
  readme <- read_text(file.path(project_root(), "README.md"))
  results <- sub("\n## Method.*", "", sub(".*\n## Results\n", "", readme))
  numbers <- function(text) unique(regmatches(text, gregexpr("[0-9]+\\.[0-9]+", text))[[1]])
  expect_gt(length(numbers(results)), 20)
  expect_equal(setdiff(numbers(results), numbers(read_text(report_file("md")))), character(0))
})

test_that("the results table of the README shows the records", {
  main <- read_run(file.path(experiment, "r01_adjusted_smoking"))$metrics
  report <- read_run(file.path(experiment, "r02_report"))$metrics
  whole <- function(m) {
    c(interval(m$risk_ratio), interval(m$odds_ratio), percent(m$risks$aspirin, 2), percent(m$risks$placebo, 2),
      interval(m$risks$needed_to_treat, 0))
  }
  part <- function(i) {
    s <- main$strata[i, ]
    c(interval(list(estimate = s$risk_ratio, low = s$low, high = s$high)), "", percent(s$aspirin_risk, 2), percent(s$placebo_risk, 2), "")
  }
  expected <- list("Adjusted for smoking" = whole(main), "Non-smokers only" = part(1), "Smokers only" = part(2),
                   "First report, not adjusted" = whole(report))
  lines <- gsub("*", "", readLines(file.path(project_root(), "README.md"), encoding = "UTF-8"), fixed = TRUE)
  for (name in names(expected)) {
    row <- trimws(strsplit(grep(paste0("^\\| ", name, " \\|"), lines, value = TRUE), "|", fixed = TRUE)[[1]])
    expect_equal(c(row, "")[3:7], expected[[name]], info = name)
  }
})
