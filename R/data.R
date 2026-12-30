# data.R
# ======
# From the raw file to a checked table, the counts per stratum and the description of the data.
#
#     data <- load_data()                  # one row per participant
#     strata_table(data, "Smoker")         # heart attacks and participants per group, smokers and others
#     data_summary(data)$balance           # do the groups differ in smoking and age?

VALUES <- list(Group = c("Placebo", "Aspirin"), HeartAttack = c("No", "Yes"), Smoker = c("No", "Yes"))
COLUMNS <- c("Id", "Group", "HeartAttack", "Smoker", "Age")
ADJUSTABLE <- c("Smoker", "Age")

#' Read the raw file. Missing columns, empty or unknown values and repeated participants are errors.
load_data <- function(path = read_settings("paths")$data) {
  data <- utils::read.csv(path, sep = ";", colClasses = "character", fileEncoding = "UTF-8-BOM")
  missing <- setdiff(COLUMNS, names(data))
  if (length(missing) > 0) {
    stop(path, ": columns are missing: ", toString(missing), ". The values must be separated by semicolons.", call. = FALSE)
  }
  data <- data[COLUMNS]
  for (column in COLUMNS) {
    empty <- is.na(data[[column]]) | data[[column]] == ""
    if (any(empty)) stop(path, ": ", column, " is empty in ", sum(empty), " rows", call. = FALSE)
  }
  for (column in names(VALUES)) {
    unknown <- setdiff(data[[column]], VALUES[[column]])
    if (length(unknown) > 0) stop(path, ": unknown values in ", column, ": ", toString(unknown), call. = FALSE)
    data[[column]] <- factor(data[[column]], levels = VALUES[[column]])
  }
  for (column in c("Id", "Age")) {
    if (!all(grepl("^[0-9]+$", data[[column]]))) stop(path, ": ", column, " must be a whole number", call. = FALSE)
    data[[column]] <- as.integer(data[[column]])
  }
  repeated <- unique(data$Id[duplicated(data$Id)])
  if (length(repeated) > 0) stop(path, ": Id is not unique: ", toString(utils::head(repeated)), call. = FALSE)
  data
}

#' Heart attacks and participants of both groups in every stratum: one row per combination of the columns in
#' `adjust_for`, or one row for all participants if it is empty.
strata_table <- function(data, adjust_for) {
  unknown <- setdiff(adjust_for, ADJUSTABLE)
  if (length(unknown) > 0) {
    stop("cannot adjust for ", toString(unknown), "; possible columns: ", toString(ADJUSTABLE), call. = FALSE)
  }
  stratum <- rep("All", nrow(data))
  if (length(adjust_for) > 0) {
    parts <- lapply(adjust_for, function(column) paste0(column, ": ", data[[column]]))
    stratum <- do.call(paste, c(parts, sep = ", "))
  }
  count <- function(rows) as.numeric(table(factor(stratum[rows], levels = sort(unique(stratum)))))
  aspirin <- data$Group == "Aspirin"
  attack <- data$HeartAttack == "Yes"
  data.frame(stratum = sort(unique(stratum)),
             aspirin_attacks = count(aspirin & attack), aspirin_n = count(aspirin),
             placebo_attacks = count(!aspirin & attack), placebo_n = count(!aspirin))
}

#' The numbers that describe the data: rates of heart attacks, and how well the two groups match.
data_summary <- function(data) {
  rates <- function(column) {
    lapply(split(data$HeartAttack == "Yes", data[[column]]), function(attack) {
      list(n = length(attack), attacks = sum(attack), rate = mean(attack))
    })
  }
  p_value <- function(x, y) stats::chisq.test(table(data[[x]], data[[y]]), correct = FALSE)$p.value
  list(
    participants = nrow(data),
    attacks = sum(data$HeartAttack == "Yes"),
    by_group = rates("Group"),
    by_smoking = rates("Smoker"),
    by_age = rates("Age"),
    p_attacks_by_age = p_value("Age", "HeartAttack"),
    balance = list(smokers = as.list(tapply(data$Smoker == "Yes", data$Group, mean)),
                   p_smoking = p_value("Group", "Smoker"), p_age = p_value("Group", "Age"))
  )
}
