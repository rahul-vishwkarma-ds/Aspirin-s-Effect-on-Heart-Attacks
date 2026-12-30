# report.R
# ========
# The two-page report on experiment 01. Every number comes from the records of the runs. The text is written here:
# read it again when the numbers change.
#
#     blocks <- report_blocks("experiments/01_aspirin_effect")   # the content: a list of blocks
#     as_markdown(blocks); as_latex(blocks)                      # the same content in two formats

REPORT_NAME <- "01_aspirin_effect_report"

# ---------------------------------------------------------------- the content

report_blocks <- function(experiment) {
  counts <- read_json(file.path(experiment, "data_summary.json"))
  labels <- c(main = "r01_adjusted_smoking", report = "r02_report", check = "r03_adjusted_smoking_age")
  runs <- lapply(labels, function(label) read_run(file.path(experiment, label)))
  metrics <- lapply(runs, `[[`, "metrics")
  list(
    block_title("Aspirin and Heart Attacks, Adjusted for Smoking",
                c("Rahul Vishwkarma · 30 December 2026",
                  "Course project with Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab, TU Dortmund")),
    block_head("Question"), block_text(question(counts)),
    block_head("Setup"), block_pair(setup_data(counts), setup_analysis(counts, runs$main)),
    block_head("Results"), results_table(metrics),
    block_figure("risk_ratios", paste("Risk with aspirin divided by risk with placebo, with 95 % intervals. Left of the dashed",
                                      "line, aspirin is better."), 0.95),
    block_head("Findings"), block_findings(main_findings(counts, metrics)),
    block_page(),
    block_title("Smokers, Non-Smokers and the First Report", "What the adjustment does, what was corrected, and what the data cannot say"),
    block_head("Smokers and non-smokers"), strata_block(metrics$main),
    block_figure("rates", "Share of men with a heart attack in each group. Both parts have the same axis.", 0.8),
    block_findings(strata_findings(metrics$main)),
    block_head("What changed since the first report"), block_findings(changes(counts, metrics)),
    block_head("Limits"), block_text(limits()),
    block_head("Sources"), block_text(sources())
  )
}

number <- function(x, digits = 2) formatC(x, format = "f", digits = digits)
count <- function(x) formatC(x, format = "d", big.mark = ",")
percent <- function(x, digits = 1) paste(number(100 * x, digits), "%")
p_value <- function(p) if (p < 0.001) sprintf("%.0e", p) else number(p, if (p < 0.1) 3 else 2)
range_text <- function(x, digits = 2) paste(number(x$low, digits), "to", number(x$high, digits))
interval <- function(x, digits = 2) paste0(number(x$estimate, digits), " (", range_text(x, digits), ")")

question <- function(counts) {
  paste("Do men who take an aspirin every two days have fewer heart attacks than men who take a placebo? The course gave the",
        "data of", count(counts$participants), "men, described as an unpublished, randomised, double-blind study from 1993. No source is",
        "named, so these are course data and not medical evidence. The two groups differ in smoking, which the first report of",
        "2024 did not consider. **Hypothesis:** men who take aspirin have a lower risk of a heart attack, also when smoking is",
        "taken into account. The adjusted risk ratio and its two-sided test decide. All results were known before this version",
        "was planned, so it is a corrected analysis and not a prediction.")
}

setup_data <- function(counts) {
  group <- counts$by_group
  smokers <- counts$balance$smokers
  ages <- range(as.integer(names(counts$by_age)))
  list(title = "Data", rows = list(
    c("Participants", paste0(count(counts$participants), " men aged ", ages[1], " to ", ages[2], ", tablets for five years")),
    c("Groups", paste(count(group$Aspirin$n), "aspirin,", count(group$Placebo$n), "placebo")),
    c("Heart attacks", paste0(group$Aspirin$attacks, " with aspirin, ", group$Placebo$attacks, " with placebo")),
    c("Smokers", paste0(percent(smokers$Aspirin), " of the aspirin group, ", percent(smokers$Placebo),
                        " of the placebo group (p = ", p_value(counts$balance$p_smoking), ")")),
    c("Age", paste0("the same in both groups (p = ", p_value(counts$balance$p_age), ")")),
    c("Quality", "no missing values, no participant twice")
  ))
}

setup_analysis <- function(counts, run) {
  settings <- run$settings
  list(title = "Analysis", rows = list(
    c("Main result", "risk ratio of Mantel and Haenszel: smokers are compared with smokers, non-smokers with non-smokers"),
    c("Risks", paste("as if both groups had the same share of smokers, that of all men:",
                     percent(counts$by_smoking$Yes$n / counts$participants))),
    c("Test", paste0("Mantel-Haenszel, limit ", settings$alpha, "; first report: Pearson's chi-squared test")),
    c("Check", "the same with groups of smoking and age"),
    c("Software", paste("own code in R", run$info$versions$R))
  ))
}

results_table <- function(metrics) {
  names <- c(main = "**Adjusted for smoking**", report = "First report, not adjusted", check = "Adjusted for smoking and age")
  rows <- lapply(names(names), function(run) {
    m <- metrics[[run]]
    c(names[[run]], interval(m$risk_ratio), interval(m$odds_ratio), percent(m$risks$aspirin, 2), percent(m$risks$placebo, 2),
      interval(m$risks$needed_to_treat, 0), p_value(m$test$p))
  })
  block_table(c("Run", "Risk ratio", "Odds ratio", "Risk, aspirin", "Risk, placebo", "Needed to treat", "p"), rows,
              note = paste("In brackets: 95 % intervals. Needed to treat: how many men have to take aspirin for five years to avoid",
                           "one heart attack. p: test of \"no difference between the groups\"."))
}

main_findings <- function(counts, metrics) {
  main <- metrics$main
  report <- metrics$report
  smoking <- counts$by_smoking
  list(
    c("Men with aspirin had fewer heart attacks, also when smoking is taken into account.",
      paste0("The adjusted risk is ", percent(main$risks$aspirin), " with aspirin and ", percent(main$risks$placebo),
             " with placebo. The risk ratio of ", number(main$risk_ratio$estimate), " (", range_text(main$risk_ratio),
             ") means a risk that is ", number(100 * (1 - main$risk_ratio$estimate), 0), " % lower.")),
    c("Smoking explains only a small part of the difference.",
      paste0("Smokers have ", number(smoking$Yes$rate / smoking$No$rate, 1), " times the risk of non-smokers (", percent(smoking$Yes$rate, 2),
             " against ", percent(smoking$No$rate, 2), "), and the aspirin group has fewer of them. So the direct comparison of the first ",
             "report favours aspirin: its risk ratio is ", number(report$risk_ratio$estimate), " instead of ",
             number(main$risk_ratio$estimate), ".")),
    c("Age changes nothing.",
      paste0("Adjusted for smoking and age, the risk ratio is ", number(metrics$check$risk_ratio$estimate, 3), " instead of ",
             number(main$risk_ratio$estimate, 3), ". Both groups have the same ages, and between 61 and 65 years the share of heart ",
             "attacks shows no sign of depending on age (p = ", p_value(counts$p_attacks_by_age), ").")),
    c("Is it worth taking aspirin? The data answer only half of this question.",
      paste0("If the difference comes from aspirin, about ", number(main$risks$needed_to_treat$estimate, 0), " men (",
             range_text(main$risks$needed_to_treat, 0), ") have to take it for five years to avoid one heart attack. The other half is ",
             "missing: aspirin can cause bleeding, and side effects were not recorded."))
  )
}

strata_block <- function(main) {
  s <- main$strata
  rows <- lapply(1:2, function(i) {
    c(c("Non-smokers", "Smokers")[i], paste(s$aspirin_attacks[i], "of", count(s$aspirin_n[i])),
      paste(s$placebo_attacks[i], "of", count(s$placebo_n[i])), percent(s$aspirin_risk[i], 2), percent(s$placebo_risk[i], 2),
      number(100 * s$difference[i], 1), paste0(number(s$risk_ratio[i]), " (", number(s$low[i]), " to ", number(s$high[i]), ")"))
  })
  block_table(c("", "Attacks, aspirin", "Attacks, placebo", "Risk, aspirin", "Risk, placebo", "Fewer per 100 men", "Risk ratio"), rows)
}

strata_findings <- function(main) {
  s <- main$strata
  list(
    c("\"Adjusted\" does not change the data.",
      paste("No participant is removed. The risk ratio is calculated for each row of the table, and the two are combined into one, so a",
            "smoker is never compared with a non-smoker. Non-smokers count more, because there are more of them.")),
    c("Relative to their risk, the difference is smaller for smokers; per 100 men, it is about the same.",
      paste0("The risk ratios ", number(s$risk_ratio[1]), " and ", number(s$risk_ratio[2]), " differ (p = ", p_value(main$homogeneity$p),
             "). But smokers start from a higher risk: with aspirin there were ", number(100 * s$difference[2], 1), " fewer attacks per 100 ",
             "smokers and ", number(100 * s$difference[1], 1), " fewer per 100 non-smokers. This gap can be chance (p = ",
             p_value(main$homogeneity_difference$p), ")."))
  )
}

changes <- function(counts, metrics) {
  smoking <- counts$by_smoking
  report <- metrics$report
  list(
    c("The groups are not comparable.",
      paste0("The report does not mention that ", percent(counts$balance$smokers$Aspirin), " of the aspirin group smoke, but ",
             percent(counts$balance$smokers$Placebo), " of the placebo group. Groups formed at random practically never differ so ",
             "much. The adjusted result is new.")),
    c("Wrong numbers.",
      paste0("The report gives 7.87 % and 3.29 % as the rates of smokers and non-smokers; ", percent(smoking$Yes$rate, 2), " and ",
             percent(smoking$No$rate, 2), " are right. In its text, the risk ratio has the interval of the odds ratio, ",
             range_text(report$odds_ratio, 3), "; its Table 2 has the right one, ", range_text(report$risk_ratio, 3), ".")),
    c("Missing parts.",
      paste0("The table of aspirin and heart attacks was missing, the effect of age was not tested, and the question whether ",
             "aspirin is worth it was not answered.")),
    c("Unclear parts.",
      paste0("The bar charts showed shares of all participants instead of rates. The confidence interval was explained as a range that ",
             "holds the true value with a probability of 95 %. The 95 % belong to the method: it gives an interval with the true value in ",
             "95 % of repeated studies.")),
    c("The results of the report are reproduced:",
      paste0("risk ratio ", number(report$risk_ratio$estimate, 3), ", odds ratio ", number(report$odds_ratio$estimate, 3),
             ", chi-squared statistic ", number(report$test$statistic, 2), "."))
  )
}

limits <- function() {
  paste("The source of the data cannot be checked, and they do not fit the description of a randomised study. If the groups",
        "differ in smoking, they may also differ in things that were not recorded, such as blood pressure or diet; no adjustment can",
        "correct that. The data hold only men between 61 and 65 years and nothing about side effects. This is not medical advice.")
}

sources <- function() {
  paste("N. Mantel, W. Haenszel (1959), J. Natl. Cancer Inst. 22, 719–748. S. Greenland, J. M. Robins (1985), Biometrics 41,",
        "55–68 (interval of the risk ratio). J. Robins, N. Breslow, S. Greenland (1986), Biometrics 42, 311–323 (interval of the odds",
        "ratio). Data and task: Case Studies I, TU Dortmund, summer 2024.")
}

# ---------------------------------------------------------------- blocks

block <- function(type, ...) structure(list(...), class = type)
block_title <- function(title, subtitle) block("title", title = title, subtitle = subtitle)
block_head <- function(text) block("head", text = text)
block_text <- function(text) block("text", text = text)
block_pair <- function(left, right) block("pair", parts = list(left, right))              # two lists of (name, text)
block_table <- function(header, rows, note = NULL) block("table", header = header, rows = rows, note = note)
block_findings <- function(pairs) block("findings", pairs = pairs)                        # (sentence in bold, text)
block_figure <- function(name, caption, width) block("figure", name = name, caption = caption, width = width)
block_page <- function() block("page")

# ---------------------------------------------------------------- Markdown

as_markdown <- function(blocks) {
  texts <- unlist(lapply(blocks, function(b) {
    switch(class(b),
      title = c(paste("#", b$title), b$subtitle),
      head = paste("##", b$text),
      text = b$text,
      pair = vapply(b$parts, function(part) md_table(c(part$title, ""), part$rows, "---"), ""),
      table = c(md_table(b$header, b$rows, "---:"), b$note),
      findings = vapply(b$pairs, function(pair) paste0("**", pair[1], "** ", pair[2]), ""),
      figure = c(sprintf("![%s](../figures/%s.png)", b$caption, b$name), b$caption),
      page = NULL
    )
  }))
  paste0(paste(texts, collapse = "\n\n"), "\n")
}

md_table <- function(header, rows, others) {
  lines <- c(list(header, c("---", rep(others, length(header) - 1))), rows)
  paste(vapply(lines, function(line) paste0("| ", paste(line, collapse = " | "), " |"), ""), collapse = "\n")
}

# ---------------------------------------------------------------- LaTeX

PREAMBLE <- r"(\documentclass[10pt,a4paper]{article}
\usepackage[T1]{fontenc}
\usepackage[utf8]{inputenc}
\usepackage{lmodern,microtype}
\usepackage[margin=1.4cm,top=1.1cm,bottom=1.0cm]{geometry}
\usepackage{xcolor}
\usepackage{amsmath,booktabs,graphicx,tabularx}
\definecolor{accent}{HTML}{1F3A7A}   % headings
\pagestyle{empty}
\setlength{\parindent}{0pt}
\newcolumntype{L}{>{\raggedright\arraybackslash}X}
\renewcommand{\arraystretch}{1.1}
\newcommand{\head}[1]{\vspace{5pt}{\large\bfseries\color{accent} #1}\par\vspace{-3pt}{\color{accent}\rule{\linewidth}{0.6pt}}\par\vspace{2pt}})"

#' Plain text with **bold** -> LaTeX
to_tex <- function(text) {
  text <- gsub("&", "\\&", text, fixed = TRUE)
  text <- gsub("\\*\\*(.+?)\\*\\*", "\\\\textbf{\\1}", text, perl = TRUE)
  text <- gsub("\"(.+?)\"", "``\\1''", text, perl = TRUE)
  text <- gsub("([0-9])e-([0-9]+)", "$\\1\\\\cdot10^{-\\2}$", text)
  text <- gsub(" %", "\\,\\%", text, fixed = TRUE)
  text <- gsub("·", "\\textperiodcentered{}", text, fixed = TRUE)
  gsub(" = ", "~=~", text, fixed = TRUE)
}

as_latex <- function(blocks) {
  body <- unlist(lapply(blocks, function(b) {
    switch(class(b),
      title = paste0("{\\LARGE\\bfseries\\color{accent} ", to_tex(b$title), "}\\par\\vspace{2pt}\n{\\small ", paste(to_tex(b$subtitle), collapse = "\\\\\n"), "}\\par"),
      head = paste0("\\head{", to_tex(b$text), "}"),
      text = paste0("{\\small ", to_tex(b$text), "\\par}"),
      pair = paste0("{\\footnotesize\n", tex_setup(b$parts[[1]]), "\\hfill\n", tex_setup(b$parts[[2]]), "\\par}"),
      table = paste0("{\\footnotesize\\setlength{\\tabcolsep}{4.5pt}\n", tex_table(b$header, b$rows), "\\par",
                     if (!is.null(b$note)) paste0("\\vspace{2pt}\n", to_tex(b$note), "\\par"), "}"),
      findings = paste(vapply(b$pairs, function(pair) {
        paste0("{\\small\\textbf{\\color{accent}", to_tex(pair[1]), "} ", to_tex(pair[2]), "\\par}\\vspace{2pt}")
      }, ""), collapse = "\n"),
      figure = paste0("\\begin{center}\\includegraphics[width=", b$width, "\\linewidth]{../figures/", b$name,
                      ".png}\\\\[-1pt]{\\footnotesize ", to_tex(b$caption), "}\\end{center}"),
      page = "\\newpage"
    )
  }))
  paste0("% Source of ", REPORT_NAME, ".pdf, made by scripts/make_report.R: change the text in R/report.R.\n", PREAMBLE,
         "\n\n\\begin{document}\n\n", paste(body, collapse = "\n\n"), "\n\n\\end{document}\n")
}

tex_row <- function(cells) paste(paste(vapply(cells, to_tex, ""), collapse = " & "), "\\\\")

tex_setup <- function(part) {
  paste0("\\begin{minipage}[t]{0.485\\linewidth}\n\\begin{tabularx}{\\linewidth}[t]{@{}lL@{}}\n",
         "\\multicolumn{2}{@{}l}{\\textbf{\\color{accent}", to_tex(part$title), "}} \\\\\n\\midrule\n",
         paste(vapply(part$rows, tex_row, ""), collapse = "\n"), "\n\\bottomrule\n\\end{tabularx}\n\\end{minipage}")
}

tex_table <- function(header, rows) {
  names <- paste(sprintf("\\textbf{\\color{accent}%s}", vapply(header, to_tex, "")), collapse = " & ")
  paste0("\\begin{tabular}[t]{@{}l", strrep("r", length(header) - 1), "@{}}\n", names, " \\\\\n\\midrule\n",
         paste(vapply(rows, tex_row, ""), collapse = "\n"), "\n\\bottomrule\n\\end{tabular}")
}
