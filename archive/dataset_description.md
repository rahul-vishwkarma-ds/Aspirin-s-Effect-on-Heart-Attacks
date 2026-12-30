# Aspirin's Effect on Heart Attacks Dataset

## Source
Raw dataset: `data/raw_data/Aspirin.csv`

## Description
This dataset comes from a randomized controlled trial investigating the effect of Aspirin on the incidence of heart attacks. 

## Key Variables Used
- **Group**: The treatment group (Categorical: Aspirin or Placebo).
- **HeartAttack**: Whether the patient suffered a heart attack (Categorical: Yes/No).
- **Smoking**: The patient's smoking status (Categorical: Smoker/Non-Smoker, mapped from Yes/No).
- **Age**: The patient's age category (Categorical factor).

## Data Processing
The raw data is processed by `R/data_prep.R`. The processing includes:
1. Loading the `.csv` file.
2. Dropping the arbitrary index column (`X`).
3. Renaming the smoking column appropriately.
4. Converting characters into explicitly mapped factors for `Group`, `HeartAttack`, `Smoking`, and `Age`.
5. Saving the clean dataset to `data/processed_data/cleaned_aspirin_data.csv`.
