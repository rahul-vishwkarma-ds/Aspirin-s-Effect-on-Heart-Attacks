# The raw file, its checks, the counts per stratum and the description of the data.

data <- load_data()

data_file <- function(lines, env = parent.frame()) {
  withr::local_tempfile(lines = lines, fileext = ".csv", .local_envir = env)
}
HEADER <- "Id;Group;HeartAttack;Smoker;Age"

test_that("the file has the participants of the report", {
  expect_identical(dim(data), c(20021L, 5L))
  expect_identical(levels(data$Group), c("Placebo", "Aspirin"))
  expect_identical(levels(data$HeartAttack), c("No", "Yes"))
  expect_identical(levels(data$Smoker), c("No", "Yes"))
  expect_identical(sort(unique(data$Age)), 61:65)
})

test_that("a file saved with commas stops and names the missing columns", {
  file <- data_file(c("Id,Group,HeartAttack,Smoker,Age", "1,Aspirin,No,No,63"))
  expect_error(load_data(file), "columns are missing: Id, Group, HeartAttack, Smoker, Age.*semicolons")
})

test_that("a renamed column stops and is named", {
  file <- data_file(c("Id;Group;HeartAttack;Smoking;Age", "1;Aspirin;No;No;63"))
  expect_error(load_data(file), "columns are missing: Smoker")
})

test_that("unknown and empty values stop with their column", {
  expect_error(load_data(data_file(c(HEADER, "1;Aspirine;No;No;63"))), "Group.*Aspirine")
  expect_error(load_data(data_file(c(HEADER, "1;Aspirin;;No;63"))), "HeartAttack.*empty")
  expect_error(load_data(data_file(c(HEADER, "1;Aspirin;No;No;"))), "Age.*empty")
  expect_error(load_data(data_file(c(HEADER, "1;Aspirin;No;No;old"))), "Age.*whole number")
})

test_that("a repeated participant stops with the Id", {
  file <- data_file(c(HEADER, "7;Aspirin;No;No;63", "7;Placebo;No;No;64"))
  expect_error(load_data(file), "Id.*7")
})

test_that("without adjustment, all participants are one stratum", {
  strata <- strata_table(data, character())
  expect_identical(strata$stratum, "All")
  expect_equal(unlist(strata[-1]), c(aspirin_attacks = 232, aspirin_n = 9987, placebo_attacks = 559, placebo_n = 10034))
})

test_that("smoking gives two strata, smoking and age ten", {
  strata <- strata_table(data, "Smoker")
  expect_identical(strata$stratum, c("Smoker: No", "Smoker: Yes"))
  expect_equal(strata$aspirin_attacks, c(157, 75))
  expect_equal(strata$aspirin_n, c(8518, 1469))
  expect_equal(strata$placebo_attacks, c(340, 219))
  expect_equal(strata$placebo_n, c(7474, 2560))
  both <- strata_table(data, c("Smoker", "Age"))
  expect_identical(nrow(both), 10L)
  expect_identical(both$stratum[1], "Smoker: No, Age: 61")
  expect_equal(sum(both$aspirin_n + both$placebo_n), 20021)
})

test_that("the counts are doubles, because products of these counts are too large for integers", {
  expect_type(strata_table(data, "Smoker")$aspirin_n, "double")
})

test_that("an unknown column to adjust for stops and names the possible ones", {
  expect_error(strata_table(data, "Smoking"), "Smoking.*Smoker, Age")
  expect_error(strata_table(data, "Group"), "Group.*Smoker, Age")
})

test_that("the summary has the rates of the groups", {
  summary <- data_summary(data)
  expect_equal(summary$participants, 20021)
  expect_equal(summary$attacks, 791)
  expect_equal(summary$by_group$Aspirin, list(n = 9987, attacks = 232, rate = 232 / 9987))
  expect_equal(summary$by_smoking$No$rate, 497 / 15992)
  expect_equal(summary$by_smoking$Yes$rate, 294 / 4029)
  expect_named(summary$by_age, as.character(61:65))
})

test_that("the summary shows that the groups differ in smoking, not in age", {
  balance <- data_summary(data)$balance
  expect_equal(balance$smokers, list(Placebo = 2560 / 10034, Aspirin = 1469 / 9987))
  expect_lt(balance$p_smoking, 1e-80)
  expect_equal(balance$p_age, 0.677, tolerance = 1e-3)
})

test_that("the summary has the test of age and heart attacks", {
  expect_equal(data_summary(data)$p_attacks_by_age, 0.944, tolerance = 1e-3)
})
