# plotting.R
# ==========
# All figures. The functions that end in _rows or _rates give the numbers, the others draw them.
#
#     plot_risk_ratios(risk_ratio_rows(metrics))             # one run: its result and its strata
#     plot_risk_ratios(summary_rows(adjusted, report))       # the main figure
#     plot_rates(group_rates(data))                          # share with a heart attack in each group

BLUE <- "#257de0"
ORANGE <- "#f47230"
INK <- "#191919"
GRAY <- "#666666"
GRID <- "#e4e4e4"

ratio_row <- function(label, ratio, main = FALSE) {
  data.frame(label = label, estimate = ratio$estimate, low = ratio$low, high = ratio$high, main = main)
}

strata_rows <- function(metrics, labels = metrics$strata$stratum) {
  rows <- with(metrics$strata, data.frame(label = labels, estimate = risk_ratio, low = low, high = high, main = FALSE))
  rows[!is.na(rows$estimate), ]
}

#' The result of a run and, if it is adjusted, of its strata.
risk_ratio_rows <- function(metrics) {
  if (nrow(metrics$strata) == 1) return(ratio_row("All men, not adjusted", metrics$risk_ratio, main = TRUE))
  rbind(ratio_row("All men, adjusted", metrics$risk_ratio, main = TRUE), strata_rows(metrics))
}

#' The main figure: the result adjusted for smoking, the first report, non-smokers and smokers.
summary_rows <- function(adjusted, report) {
  rbind(ratio_row("All men, adjusted for smoking", adjusted$risk_ratio, main = TRUE),
        ratio_row("All men, first report", report$risk_ratio),
        strata_rows(adjusted, c("Non-smokers", "Smokers")))
}

#' Share of men with a heart attack in both groups, by smoking and by age.
group_rates <- function(data) {
  panel <- function(name, level) {
    rates <- stats::aggregate(list(rate = data$HeartAttack == "Yes"), list(level = level, group = data$Group), mean)
    data.frame(panel = name, rates)
  }
  rates <- rbind(panel("By smoking", ifelse(data$Smoker == "Yes", "Smokers", "Non-smokers")),
                 panel("By age", as.character(data$Age)))
  rates$panel <- factor(rates$panel, levels = c("By smoking", "By age"))
  rates$group <- factor(rates$group, levels = c("Placebo", "Aspirin"))
  rates
}

theme_report <- function() {
  ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      text = ggplot2::element_text(color = INK), axis.text = ggplot2::element_text(color = GRAY),
      axis.title = ggplot2::element_text(color = GRAY, size = 10),
      panel.grid.minor = ggplot2::element_blank(), panel.grid.major = ggplot2::element_line(color = GRID, linewidth = 0.3),
      plot.background = ggplot2::element_rect(fill = "white", color = NA), legend.title = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(color = INK, hjust = 0, size = 11), plot.margin = ggplot2::margin(6, 10, 6, 6)
    )
}

#' Risk ratios with their 95 % intervals, one row each; the main result in blue. The dashed line is "no effect".
plot_risk_ratios <- function(rows) {
  rows$label <- factor(rows$label, levels = rev(rows$label))
  rows$text <- sprintf("%.2f (%.2f to %.2f)", rows$estimate, rows$low, rows$high)
  limits <- c(min(0.3, rows$low * 0.95), max(1.05, rows$high * 1.05))
  ggplot2::ggplot(rows, ggplot2::aes(x = .data$estimate, y = .data$label, color = .data$main)) +
    ggplot2::geom_vline(xintercept = 1, color = GRAY, linewidth = 0.5, linetype = "dashed") +
    ggplot2::geom_segment(ggplot2::aes(x = .data$low, xend = .data$high, yend = .data$label), linewidth = 0.9) +
    ggplot2::geom_point(size = 3.2) +
    ggplot2::geom_text(ggplot2::aes(label = .data$text), x = log10(limits[2] * 1.05), color = INK, hjust = 0, size = 3.5) +
    ggplot2::scale_color_manual(values = c("TRUE" = BLUE, "FALSE" = GRAY), guide = "none") +
    ggplot2::scale_x_log10(breaks = c(0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.8, 1, 1.5, 2, 3)) +
    ggplot2::coord_cartesian(xlim = limits, clip = "off") +
    ggplot2::labs(x = "Risk of a heart attack with aspirin, divided by the risk with placebo (1 = no effect)", y = NULL) +
    theme_report() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), plot.margin = ggplot2::margin(6, 120, 6, 6),
                   axis.text.y = ggplot2::element_text(color = INK, size = 10.5))
}

#' Share with a heart attack, side by side and on the same axis.
plot_rates <- function(rates) {
  labels <- rates[rates$panel == "By smoking", ]
  labels$text <- sprintf("%.1f", 100 * labels$rate)
  dodge <- ggplot2::position_dodge(width = 0.62)
  ggplot2::ggplot(rates, ggplot2::aes(x = .data$level, y = 100 * .data$rate, fill = .data$group)) +
    ggplot2::geom_col(position = dodge, width = 0.56) +
    ggplot2::geom_text(ggplot2::aes(label = .data$text, group = .data$group), data = labels, position = dodge,
                       vjust = -0.5, color = INK, size = 3.4) +
    ggplot2::facet_grid(~panel, scales = "free_x", space = "free_x") +
    ggplot2::scale_fill_manual(values = c(Placebo = ORANGE, Aspirin = BLUE)) +
    ggplot2::scale_y_continuous(limits = c(0, 100 * max(rates$rate) * 1.12), expand = c(0, 0)) +
    ggplot2::labs(x = NULL, y = "Men with a heart attack [%]") +
    theme_report() +
    ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(), legend.position = "bottom",
                   panel.spacing = grid::unit(18, "pt"))
}

save_figure <- function(figure, path, width, height) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(path, figure, width = width, height = height, dpi = 160, bg = "white")
  invisible(path)
}
