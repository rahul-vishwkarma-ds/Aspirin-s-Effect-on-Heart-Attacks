# Aspirin's Effect on Heart Attacks: Contingency Tables

**Project 3: Aspirin, the miracle drug?**

This repository contains a descriptive and inferential statistical analysis project completed for the **Case Studies I** course at **TU Dortmund, Department of Statistics**. The study investigates the effect of regular aspirin consumption on the prevention of heart attacks.

---

## 📑 Table of Contents
- [Project Overview](#-project-overview)
- [Methodology & Research Questions](#-methodology--research-questions)
- [Data Provenance & Codebook](#-data-provenance--codebook)
- [Repository Structure](#-repository-structure)
- [Prerequisites & Installation](#-prerequisites--installation)
- [Usage (Reproducing the Analysis)](#-usage-reproducing-the-analysis)
- [Authors & Contact](#-authors--contact)
- [License & Usage](#-license--usage)

---

## 📌 Project Overview

The dataset originates from an unpublished double-blind experimental study conducted in 1993. Over a period of five years, 20,021 male participants were randomly given either an aspirin tablet or a placebo every two days.

The primary goal of the analysis is to form 2x2 contingency tables to test for the independence of categorical variables and calculate the strength of associations (Risk Ratio and Odds Ratio) between taking aspirin and suffering a heart attack.

---

## 🎯 Methodology & Research Questions

The analysis is driven by exploratory data analysis (EDA) techniques and Chi-Squared association tests, answering the following core research questions:

1. **Distribution:** How does the distribution of heart attacks vary among different treatment groups, smoking habits, and age groups?
2. **Measures of Association:** What is the Risk Ratio (RR) and Odds Ratio (OR) of suffering a heart attack when taking aspirin versus a placebo?
3. **Chi-Squared Test:** Is there a statistically significant dependency between taking aspirin and preventing heart attacks?

---

## 📊 Data Provenance & Codebook

The dataset originates from a 1993 double-blind experimental medical study. The raw data is provided as a CSV file (`Aspirin.csv`).

**Core Variables Analyzed:**
- `Group`: Treatment group ("Aspirin" or "Placebo")
- `HeartAttack`: Did the participant suffer a heart attack? ("Yes" or "No")
- `Smoking`: Is the participant a smoker? ("Smoker" or "Non-Smoker")
- `Age`: Age of the participant (61, 62, 63, 64, 65)

> **Note on Data Access:** The raw datasets are stored in `data/raw_data/`. All derived cleaning steps are fully documented and reproducible via the provided pipeline scripts.

---

## 📂 Repository Structure

This project strictly adheres to a standard reproducible scientific computing structure:

```text
.
├── Aspirin-s-Effect-on-Heart-Attacks.Rproj   # RStudio Project File
├── README.md                                 # Project documentation
├── data/
│   ├── raw_data/                             # Immutable raw dataset (Aspirin.csv)
│   ├── processed_data/                       # Cleaned data ready for analysis
│   └── metadata/                             # Data dictionaries and codebooks
├── Rmd/
│   └── Project_3.Rmd                         # Main RMarkdown analysis script
├── R/                                        # Reusable logic modules
│   ├── data_prep.R                           # Data cleaning and caching logic
│   └── plotting_helpers.R                    # Custom plotting functions (Bar charts)
├── scripts/
│   └── run_analysis.R                        # Main execution script to generate results
├── references/                               # Bibliography and assignments
├── manuscript/                               # LaTeX source code and final paper
└── output/                                   # Generated results
    ├── Report_Project_3_Contingency_Tables_Final.pdf
    └── figures/                              # Exported plots (Relative frequencies)
```

---

## 🛠️ Prerequisites & Installation

To run this analysis locally, you will need the following environment:

- **Language:** R (version 4.2.3 or higher recommended)
- **IDE:** RStudio
- **Dependencies:** The following R packages must be installed:

```r
install.packages(c("dplyr", "ggplot2", "epitools"))
```

---

## 🚀 Usage (Reproducing the Analysis)

This project is designed for full computational reproducibility.

1. **Clone the repository** to your local machine.
2. **Ensure you have the data:** Verify that `Aspirin.csv` is placed inside the `data/raw_data/` directory.
3. **Open the Project:** Double-click the `Aspirin-s-Effect-on-Heart-Attacks.Rproj` file to open RStudio. This ensures your working directory is automatically set to the project root.
4. **Execute the Code (Option A):** Run `source("scripts/run_analysis.R")`. This will automatically clean the data, cache it to `processed_data/`, run the Chi-Squared models, and export all plots to `output/figures/`.
5. **Generate the Report (Option B):** Open `Rmd/Project_3.Rmd` and click the **Knit** button to generate the complete HTML/PDF statistical report.

---

## 👨‍💻 Authors & Contact

**Rahul Ramesh Vishwkarma**
- *Institution:* TU Dortmund University
- *Department:* Department of Statistics
- *Group:* 17 (Case Studies I)
- *Contact:* Please reach out via email for any inquiries regarding this analysis.

---

## 📜 License & Usage

This project was developed as an academic assignment for the Case Studies I course at TU Dortmund. It is shared here for portfolio and educational purposes.
