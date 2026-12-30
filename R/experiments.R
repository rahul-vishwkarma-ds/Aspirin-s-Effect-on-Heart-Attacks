# experiments.R
# =============
# A plan (experiments/<plan>/hypothesis.yaml) lists runs, a run folder keeps everything about one analysis.
#
#     plan <- read_plan("experiments/01_aspirin_effect")
#     run_plan(plan)                                                    # every run that is not finished yet
#     run <- read_run("experiments/01_aspirin_effect/r01_adjusted_smoking")
#     run$metrics$risk_ratio
#
# Files of a run folder:
#
#   analysis.yaml    the settings that were used
#   metrics.json     all results
#   risk_ratios.png  the result and its strata
#   run_info.json    time, data file, git commit, versions; written last, so a run with this file is finished

PACKAGES <- c("ggplot2", "jsonlite", "yaml")
RUN_LABEL <- "^r[0-9]{2}_[A-Za-z0-9_]+$"

#' statement and runs of a plan; the runs are complete settings.
read_plan <- function(folder) {
  file <- file.path(folder, "hypothesis.yaml")
  if (!file.exists(file)) stop("no plan found: ", file, call. = FALSE)
  raw <- yaml::read_yaml(file)
  unknown <- setdiff(names(raw), c("statement", "runs"))
  if (length(unknown) > 0) stop(file, ": unknown keys: ", toString(unknown), call. = FALSE)
  wrong <- names(raw$runs)[!grepl(RUN_LABEL, names(raw$runs))]
  if (length(wrong) > 0) stop(file, ": a run must be called like r01_name, not ", toString(wrong), call. = FALSE)
  list(folder = normalizePath(folder), statement = raw$statement,
       runs = lapply(raw$runs, function(changes) read_settings("analysis", as.list(changes))))
}

#' Describe the data and run everything that is not finished. Existing results are never overwritten: if they
#' were made with other settings or data, this stops.
run_plan <- function(plan, out = plan$folder, dry_run = FALSE) {
  data_path <- read_settings("paths")$data
  folders <- file.path(out, names(plan$runs))
  finished <- is_finished(folders)
  for (i in which(finished)) check_run(folders[i], plan$runs[[i]], data_path)
  summary_file <- file.path(out, "data_summary.json")
  if (all(finished) && file.exists(summary_file)) {
    message("nothing to do: every run is finished")
    return(invisible(folders))
  }
  if (dry_run) {
    for (label in names(plan$runs)[!finished]) message("would run ", label)
    return(invisible(folders))
  }
  data <- load_data(data_path)
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  write_json(data_summary(data), summary_file)
  for (i in which(!finished)) {
    metrics <- run_analysis(folders[i], plan$runs[[i]], data)
    message(names(plan$runs)[i], ": ", describe(metrics))
  }
  invisible(folders)
}

#' One analysis with all its records.
run_analysis <- function(folder, settings, data = load_data()) {
  metrics <- analyze(data, settings)
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  write_settings(settings, file.path(folder, "analysis.yaml"))
  write_json(metrics, file.path(folder, "metrics.json"))
  rows <- risk_ratio_rows(metrics)
  save_figure(plot_risk_ratios(rows), file.path(folder, "risk_ratios.png"), width = 8, height = 1.2 + 0.3 * nrow(rows))
  write_json(run_info(nrow(data)), file.path(folder, "run_info.json"))
  invisible(metrics)
}

#' The most important numbers in one line.
describe <- function(metrics) {
  with(metrics$risk_ratio, sprintf("risk ratio %.3f (%.3f to %.3f), p = %.2g", estimate, low, high, metrics$test$p))
}

is_finished <- function(folder) file.exists(file.path(folder, "run_info.json"))

read_run <- function(folder) {
  if (!is_finished(folder)) stop("not a finished run: ", folder, call. = FALSE)
  list(settings = read_settings("analysis", path = file.path(folder, "analysis.yaml")),
       metrics = read_json(file.path(folder, "metrics.json")), info = read_json(file.path(folder, "run_info.json")))
}

#' Stop if a finished run has other settings than expected, or was made from another data file.
check_run <- function(folder, settings, data_path = read_settings("paths")$data) {
  run <- read_run(folder)
  text <- function(value) if (length(value) == 0) "nothing" else toString(value)
  for (key in names(settings)) {
    if (!identical(run$settings[[key]], settings[[key]])) {
      stop(basename(folder), " was made with other settings: ", key, " is ", text(run$settings[[key]]),
           ", but the plan has ", text(settings[[key]]), ". Use another folder (--out).", call. = FALSE)
    }
  }
  if (!identical(run$info$data_md5, unname(tools::md5sum(data_path)))) {
    stop(basename(folder), " was made with other data than ", data_path, ". Use another folder (--out).", call. = FALSE)
  }
}

#' base/r<NN>_<name> with the next free number.
next_run_folder <- function(base, name) {
  existing <- list.files(base, pattern = "^r[0-9]{2}_")
  number <- max(0, as.integer(substr(existing, 2, 3))) + 1
  file.path(base, sprintf("r%02d_%s", number, name))
}

run_info <- function(participants) {
  data_path <- read_settings("paths")$data
  installed <- lapply(stats::setNames(PACKAGES, PACKAGES), function(name) as.character(utils::packageVersion(name)))
  list(created = format(Sys.time(), "%Y-%m-%dT%H:%M:%S"),
       data = sub(paste0(project_root(), "/"), "", data_path, fixed = TRUE),   # the same on every computer
       data_md5 = unname(tools::md5sum(data_path)), participants = participants, git = git_describe(),
       versions = c(list(R = as.character(getRversion())), installed))
}

#' Commit of the code, with '-dirty' if R/, scripts/ or configs/ have changes that are not committed.
git_describe <- function() {
  git <- function(...) {
    suppressWarnings(system2("git", c("-C", shQuote(project_root()), ...), stdout = TRUE, stderr = FALSE))
  }
  commit <- tryCatch(git("rev-parse", "--short", "HEAD"), error = function(e) character())
  if (length(commit) != 1) return("unknown")
  paste0(commit, if (length(git("status", "--porcelain", "--", "R", "scripts", "configs")) > 0) "-dirty")
}

read_json <- function(path) jsonlite::read_json(path, simplifyVector = TRUE)

#' Numbers with all digits; NA and NULL as null.
write_json <- function(value, path) {
  jsonlite::write_json(value, path, auto_unbox = TRUE, digits = NA, pretty = TRUE, null = "null", na = "null")
}

#' Arguments of a script: c("plan", "--out", "x", "--dry-run") -> list(positional = "plan", out = "x", "dry-run" = TRUE).
#' An option can be repeated. Unknown options stop.
read_arguments <- function(args, values = character(), flags = character()) {
  result <- list(positional = character())
  while (length(args) > 0) {
    name <- sub("^--", "", args[1])
    if (!startsWith(args[1], "--")) {
      result$positional <- c(result$positional, args[1])
    } else if (name %in% flags) {
      result[[name]] <- TRUE
    } else if (name %in% values) {
      if (length(args) < 2) stop("--", name, " needs a value", call. = FALSE)
      result[[name]] <- c(result[[name]], args[2])
      args <- args[-1]
    } else {
      stop("unknown option ", args[1], "; possible: ", toString(paste0("--", c(values, flags))), call. = FALSE)
    }
    args <- args[-1]
  }
  result
}
