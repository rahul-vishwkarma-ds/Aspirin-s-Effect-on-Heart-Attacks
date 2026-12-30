library(ggplot2)
library(epitools)

plot_relative_frequency <- function(data_set, x_var, out_path = NULL) {
  p <- ggplot(data = data_set, aes_string(x = x_var, fill = "HeartAttack")) +
    geom_bar(aes(y = (..count..)/sum(..count..)), position = "dodge") +
    labs(y = "Relative Frequency", title = paste("Heart Attack Frequency by", x_var)) +
    scale_fill_manual(values = c("green", "red")) +
    theme_minimal()
  
  if(!is.null(out_path)) ggsave(out_path, plot = p, width = 6, height = 4)
  return(p)
}

calculate_statistics <- function(contingency_table) {
  cat("\n--- Contingency Table ---\n")
  print(addmargins(contingency_table))
  
  cat("\n--- Relative Frequency ---\n")
  print(addmargins(prop.table(contingency_table)))
  
  cat("\n--- Risk Ratio ---\n")
  rr <- epitools::riskratio(contingency_table, rev = "rows", correction = FALSE, method = "wald", conf.level = 0.95)
  print(rr$measure)
  
  cat("\n--- Odds Ratio ---\n")
  or <- epitools::oddsratio(contingency_table, rev = "rows", correction = FALSE, method = "wald", conf.level = 0.95)
  print(or$measure)
  
  cat("\n--- Chi-Square Test ---\n")
  print(chisq.test(contingency_table, correct = FALSE))
}
