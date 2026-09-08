# Aspirin's Effect on Heart Attacks: Contingency Tables

**Project 3: Aspirin, the miracle drug?**

This repository contains a descriptive and inferential statistical analysis project completed for the **Case Studies I** course at **TU Dortmund, Department of Statistics**. The study investigates the effect of regular aspirin consumption on the prevention of heart attacks.

## 📌 Project Overview
The dataset originates from an unpublished double-blind experimental study conducted in 1993. Over a period of five years, 20,021 male participants were randomly given either an aspirin tablet or a placebo every two days. 

The primary goal of the analysis is to form 2x2 contingency tables to test for the independence of categorical variables and calculate the strength of associations (Risk Ratio and Odds Ratio) between taking aspirin and suffering a heart attack.

## 📊 Dataset & Variables
The dataset (`Aspirin.csv`) contains 20,021 observations across four categorical variables:
- `Group`: Treatment group ("Aspirin" or "Placebo")
- `HeartAttack`: Did the participant suffer a heart attack? ("Yes" or "No")
- `Smoking`: Is the participant a smoker? ("Smoker" or "Non-Smoker")
- `Age`: Age of the participant (61, 62, 63, 64, 65)

*(Note: Ensure `Aspirin.csv` is placed in the `data/raw/` folder before running the analysis script).*

## 🎯 Key Research Questions
1. **Distribution:** How does the distribution of heart attacks vary among different treatment groups, smoking habits, and age groups?
2. **Measures of Association:** What is the Risk Ratio (RR) and Odds Ratio (OR) of suffering a heart attack when taking aspirin versus a placebo?
3. **Chi-Squared Test:** Is there a statistically significant dependency between taking aspirin and preventing heart attacks?

## 📂 Repository Structure
This project follows a standard R Data Science project structure:

```text
.
├── .git/
├── .gitignore
├── Aspirin-s-Effect-on-Heart-Attacks.Rproj   # RStudio Project File
├── README.md                                 # Project documentation
├── analysis/
│   └── Project_3.Rmd                         # Main RMarkdown analysis script
├── data/
│   └── raw/
│       └── [Place Aspirin.csv here]          # Dataset (currently not tracked)
├── R/                                        # Reserved for R helper functions
├── references/                               # Bibliography
└── reports/                                  # Generated reports and task instructions
    ├── Project_3.pdf
    ├── project_3_eng.pdf
    └── Report_Project_3_Contingency_Tables_Final.pdf
```

## 🛠️ Technologies & Libraries Used
- **Language:** R
- **Environment:** RStudio
- **Key Packages:**
  - `dplyr` (Data manipulation)
  - `ggplot2` (Data visualization, Bar plots)
  - `epitools` (Calculating Risk Ratios and Odds Ratios)

## 🚀 How to Run the Analysis
1. Clone the repository to your local machine.
2. Ensure you have the `Aspirin.csv` file and place it inside the `data/raw/` directory.
3. Open `Aspirin-s-Effect-on-Heart-Attacks.Rproj` in RStudio to set the project root.
4. Install required libraries:
   ```R
   install.packages(c("dplyr", "ggplot2", "epitools"))
   ```
5. Open the notebook inside the `analysis/` folder.
6. Click **Knit** to execute the statistical tests and generate the HTML/PDF reports.

## 👨‍💻 Author
**Rahul Ramesh Vishwkarma**  
*TU Dortmund University*  
*Matriculation Number: 236862*  
*Group: 17*
