# The plan, the run folders and the scripts.

plan_folder <- file.path(project_root(), "experiments", "01_aspirin_effect")
plan <- read_plan(plan_folder)

times <- function(folder) {
  files <- list.files(folder, recursive = TRUE, full.names = TRUE)
  stats::setNames(tools::md5sum(files), files)
}

test_that("the plan has the main result, the report and the check", {
  expect_named(plan$runs, c("r01_adjusted_smoking", "r02_report", "r03_adjusted_smoking_age"))
  expect_match(plan$statement, "also when smoking is taken into account")
  expect_identical(plan$runs$r02_report$adjust_for, character())
})

test_that("a plan with a wrong label or an unknown key stops", {
  folder <- withr::local_tempdir()
  writeLines(c("statement: s", "runs: {adjusted: {adjust_for: []}}"), file.path(folder, "hypothesis.yaml"))
  expect_error(read_plan(folder), "r01_name.*adjusted")
  writeLines(c("statement: s", "seed: 1", "runs: {r01_a: {}}"), file.path(folder, "hypothesis.yaml"))
  expect_error(read_plan(folder), "seed")
})

test_that("a plan runs completely, and a second time changes nothing", {
  out <- withr::local_tempdir()
  expect_message(run_plan(plan, out), "r03_adjusted_smoking_age")
  expect_true(all(is_finished(file.path(out, names(plan$runs)))))
  expect_true(file.exists(file.path(out, "data_summary.json")))
  before <- times(out)
  expect_message(run_plan(plan, out), "nothing to do")
  expect_identical(times(out), before)
})

test_that("a run records settings, metrics, data, code and versions", {
  folder <- file.path(withr::local_tempdir(), "r01_a")
  metrics <- run_analysis(folder, read_settings("analysis"))
  run <- read_run(folder)
  expect_identical(run$settings, read_settings("analysis"))
  expect_equal(run$metrics$risk_ratio, metrics$risk_ratio)
  expect_equal(run$metrics$strata$risk_ratio, metrics$strata$risk_ratio)
  expect_identical(run$info$data, "data/raw/Aspirin.csv")
  expect_identical(run$info$data_md5, unname(tools::md5sum(read_settings("paths")$data)))
  expect_match(run$info$git, "^[0-9a-f]{7,}(-dirty)?$|^unknown$")
  expect_true(all(c("R", "jsonlite", "yaml") %in% names(run$info$versions)))
  expect_true(file.exists(file.path(folder, "risk_ratios.png")))
})

test_that("results with other settings stop the plan and are not overwritten", {
  out <- withr::local_tempdir()
  run_analysis(file.path(out, "r01_adjusted_smoking"), read_settings("analysis", list(alpha = 0.01)))
  before <- times(out)
  expect_error(run_plan(plan, out), "r01_adjusted_smoking.*alpha.*0.01.*0.05")
  expect_identical(times(out), before)
})

test_that("results from another data file stop the plan", {
  out <- withr::local_tempdir()
  folder <- file.path(out, "r01_adjusted_smoking")
  run_analysis(folder, read_settings("analysis"))
  info <- read_json(file.path(folder, "run_info.json"))
  info$data_md5 <- "0"
  write_json(info, file.path(folder, "run_info.json"))
  expect_error(run_plan(plan, out), "r01_adjusted_smoking.*other data")
})

test_that("a run that was stopped halfway is repeated", {
  folder <- file.path(withr::local_tempdir(), "r01_adjusted_smoking")
  run_analysis(folder, read_settings("analysis"))
  file.remove(file.path(folder, "run_info.json"))
  expect_false(is_finished(folder))
  expect_message(run_plan(plan, dirname(folder)), "r01_adjusted_smoking")
  expect_true(is_finished(folder))
})

test_that("a dry run only says what it would do", {
  out <- withr::local_tempdir()
  expect_message(run_plan(plan, out, dry_run = TRUE), "would run r01_adjusted_smoking")
  expect_identical(list.files(out), character())
})

test_that("a new run gets the next free number", {
  base <- withr::local_tempdir()
  expect_identical(basename(next_run_folder(base, "age")), "r01_age")
  dir.create(file.path(base, "r07_other"))
  expect_identical(basename(next_run_folder(base, "age")), "r08_age")
})

test_that("arguments of the scripts are read, and unknown ones stop", {
  args <- read_arguments(c("plan", "--out", "x", "--set", "a=1", "--set", "b=2", "--dry-run"),
                         values = c("out", "set"), flags = "dry-run")
  expect_identical(args, list(positional = "plan", out = "x", set = c("a=1", "b=2"), "dry-run" = TRUE))
  expect_error(read_arguments("--ouy", values = "out"), "--ouy.*--out")
  expect_error(read_arguments("--out", values = "out"), "--out needs a value")
})

test_that("the committed results are those of the current code and data", {
  out <- withr::local_tempdir()
  suppressMessages(run_plan(plan, out))
  for (file in c("data_summary.json", file.path(names(plan$runs), "metrics.json"))) {
    expect_equal(read_json(file.path(plan_folder, file)), read_json(file.path(out, file)), tolerance = 1e-10)
  }
})

test_that("the scripts work from the command line", {
  withr::local_dir(project_root())
  out <- withr::local_tempdir()
  output <- system2("Rscript", c("scripts/run_hypothesis.R", "experiments/01_aspirin_effect", "--out", out, "--dry-run"),
                    stdout = TRUE, stderr = TRUE)
  expect_match(paste(output, collapse = "\n"), "would run r02_report")
  expect_identical(list.files(out), character())
})
