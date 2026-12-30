# The YAML files and the settings made from them.

test_that("the default analysis is adjusted for smoking", {
  settings <- read_settings("analysis")
  expect_identical(settings$adjust_for, "Smoker")
  expect_identical(settings$test, "mantel_haenszel")
  expect_identical(settings$alpha, 0.05)
  expect_identical(settings$level, 0.95)
})

test_that("changes replace the values of the file", {
  settings <- read_settings("analysis", list(adjust_for = c("Smoker", "Age"), alpha = 0.01))
  expect_identical(settings$adjust_for, c("Smoker", "Age"))
  expect_identical(settings$alpha, 0.01)
  expect_identical(settings$level, 0.95)
})

test_that("written settings are read back unchanged", {
  for (columns in list(character(), "Smoker", c("Smoker", "Age"))) {
    settings <- read_settings("analysis", list(adjust_for = columns))
    file <- withr::local_tempfile(fileext = ".yaml")
    write_settings(settings, file)
    expect_identical(read_settings("analysis", path = file), settings)
  }
})

test_that("unknown and missing keys stop and are named", {
  expect_error(read_settings("analysis", list(alhpa = 0.01)), "unknown.*alhpa")
  file <- withr::local_tempfile(lines = "alpha: 0.05")
  expect_error(read_settings("analysis", path = file), "missing.*adjust_for")
})

test_that("values that make no sense stop", {
  expect_error(read_settings("analysis", list(test = "fisher")), "test.*mantel_haenszel, pearson")
  expect_error(read_settings("analysis", list(alpha = 5)), "alpha.*between 0 and 1")
  expect_error(read_settings("analysis", list(level = "high")), "level.*between 0 and 1")
  expect_error(read_settings("analysis", list(adjust_for = "Smoker", test = "pearson")), "pearson.*without")
})

test_that("settings cannot be changed after they are read", {
  settings <- read_settings("analysis")
  expect_error(settings$alpha <- 0.5, "read-only")
  expect_error(settings[["alpha"]] <- 0.5, "read-only")
})

test_that("paths are absolute, from any folder of the project", {
  expect_true(file.exists(read_settings("paths")$data))
  withr::local_dir(file.path(project_root(), "docs"))
  expect_true(file.exists(read_settings("paths")$data))
})

test_that("a folder outside the project is an error that says what to do", {
  withr::local_dir(withr::local_tempdir())
  expect_error(project_root(), "inside the project folder")
})

test_that("KEY=VALUE is read as YAML", {
  expect_identical(parse_changes("alpha=0.01"), list(alpha = 0.01))
  expect_identical(parse_changes(c("adjust_for=[Smoker, Age]", "test=pearson")),
                   list(adjust_for = c("Smoker", "Age"), test = "pearson"))
  expect_identical(parse_changes("adjust_for=[]"), list(adjust_for = character()))
  expect_identical(parse_changes(NULL), list())
  expect_error(parse_changes("alpha"), "KEY=VALUE")
  expect_error(parse_changes("adjust_for="), "adjust_for has no value.*adjust_for=\\[\\]")
  expect_error(parse_changes("adjust_for=null"), "has no value")
})

test_that("the lock file has every package that DESCRIPTION names, also those for tests and notebooks", {
  fields <- read.dcf(file.path(project_root(), "DESCRIPTION"), c("Imports", "Suggests"))
  packages <- trimws(unlist(strsplit(fields, ",")))
  locked <- names(jsonlite::read_json(file.path(project_root(), "renv.lock"))$Packages)
  expect_equal(setdiff(packages, locked), character(0))
})
