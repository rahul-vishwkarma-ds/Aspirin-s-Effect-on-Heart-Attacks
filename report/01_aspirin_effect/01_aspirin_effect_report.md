# Aspirin and Heart Attacks, Adjusted for Smoking

Rahul Vishwkarma · 30 December 2026

Course project with Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab, TU Dortmund

## Question

Do men who take an aspirin every two days have fewer heart attacks than men who take a placebo? The course gave the data of 20,021 men, described as an unpublished, randomised, double-blind study from 1993. No source is named, so these are course data and not medical evidence. The two groups differ in smoking, which the first report of 2024 did not consider. **Hypothesis:** men who take aspirin have a lower risk of a heart attack, also when smoking is taken into account. The adjusted risk ratio and its two-sided test decide. All results were known before this version was planned, so it is a corrected analysis and not a prediction.

## Setup

| Data |  |
| --- | --- |
| Participants | 20,021 men aged 61 to 65, tablets for five years |
| Groups | 9,987 aspirin, 10,034 placebo |
| Heart attacks | 232 with aspirin, 559 with placebo |
| Smokers | 14.7 % of the aspirin group, 25.5 % of the placebo group (p = 5e-81) |
| Age | the same in both groups (p = 0.68) |
| Quality | no missing values, no participant twice |

| Analysis |  |
| --- | --- |
| Main result | risk ratio of Mantel and Haenszel: smokers are compared with smokers, non-smokers with non-smokers |
| Risks | as if both groups had the same share of smokers, that of all men: 20.1 % |
| Test | Mantel-Haenszel, limit 0.05; first report: Pearson's chi-squared test |
| Check | the same with groups of smoking and age |
| Software | own code in R 4.3.3 |

## Results

| Run | Risk ratio | Odds ratio | Risk, aspirin | Risk, placebo | Needed to treat | p |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **Adjusted for smoking** | 0.46 (0.40 to 0.54) | 0.45 (0.38 to 0.52) | 2.50 % | 5.36 % | 35 (29 to 43) | 5e-25 |
| First report, not adjusted | 0.42 (0.36 to 0.48) | 0.40 (0.35 to 0.47) | 2.32 % | 5.57 % | 31 (26 to 37) | 4e-32 |
| Adjusted for smoking and age | 0.46 (0.40 to 0.54) | 0.45 (0.38 to 0.52) | 2.50 % | 5.36 % | 35 (29 to 43) | 4e-25 |

In brackets: 95 % intervals. Needed to treat: how many men have to take aspirin for five years to avoid one heart attack. p: test of "no difference between the groups".

![Risk with aspirin divided by risk with placebo, with 95 % intervals. Left of the dashed line, aspirin is better.](../figures/risk_ratios.png)

Risk with aspirin divided by risk with placebo, with 95 % intervals. Left of the dashed line, aspirin is better.

## Findings

**Men with aspirin had fewer heart attacks, also when smoking is taken into account.** The adjusted risk is 2.5 % with aspirin and 5.4 % with placebo. The risk ratio of 0.46 (0.40 to 0.54) means a risk that is 54 % lower.

**Smoking explains only a small part of the difference.** Smokers have 2.3 times the risk of non-smokers (7.30 % against 3.11 %), and the aspirin group has fewer of them. So the direct comparison of the first report favours aspirin: its risk ratio is 0.42 instead of 0.46.

**Age changes nothing.** Adjusted for smoking and age, the risk ratio is 0.463 instead of 0.464. Both groups have the same ages, and between 61 and 65 years the share of heart attacks shows no sign of depending on age (p = 0.94).

**Is it worth taking aspirin? The data answer only half of this question.** If the difference comes from aspirin, about 35 men (29 to 43) have to take it for five years to avoid one heart attack. The other half is missing: aspirin can cause bleeding, and side effects were not recorded.

# Smokers, Non-Smokers and the First Report

What the adjustment does, what was corrected, and what the data cannot say

## Smokers and non-smokers

|  | Attacks, aspirin | Attacks, placebo | Risk, aspirin | Risk, placebo | Fewer per 100 men | Risk ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Non-smokers | 157 of 8,518 | 340 of 7,474 | 1.84 % | 4.55 % | 2.7 | 0.41 (0.34 to 0.49) |
| Smokers | 75 of 1,469 | 219 of 2,560 | 5.11 % | 8.55 % | 3.4 | 0.60 (0.46 to 0.77) |

![Share of men with a heart attack in each group. Both parts have the same axis.](../figures/rates.png)

Share of men with a heart attack in each group. Both parts have the same axis.

**"Adjusted" does not change the data.** No participant is removed. The risk ratio is calculated for each row of the table, and the two are combined into one, so a smoker is never compared with a non-smoker. Non-smokers count more, because there are more of them.

**Relative to their risk, the difference is smaller for smokers; per 100 men, it is about the same.** The risk ratios 0.41 and 0.60 differ (p = 0.016). But smokers start from a higher risk: with aspirin there were 3.4 fewer attacks per 100 smokers and 2.7 fewer per 100 non-smokers. This gap can be chance (p = 0.38).

## What changed since the first report

**The groups are not comparable.** The report does not mention that 14.7 % of the aspirin group smoke, but 25.5 % of the placebo group. Groups formed at random practically never differ so much. The adjusted result is new.

**Wrong numbers.** The report gives 7.87 % and 3.29 % as the rates of smokers and non-smokers; 7.30 % and 3.11 % are right. In its text, the risk ratio has the interval of the odds ratio, 0.345 to 0.471; its Table 2 has the right one, 0.359 to 0.485.

**Missing parts.** The table of aspirin and heart attacks was missing, the effect of age was not tested, and the question whether aspirin is worth it was not answered.

**Unclear parts.** The bar charts showed shares of all participants instead of rates. The confidence interval was explained as a range that holds the true value with a probability of 95 %. The 95 % belong to the method: it gives an interval with the true value in 95 % of repeated studies.

**The results of the report are reproduced:** risk ratio 0.417, odds ratio 0.403, chi-squared statistic 139.15.

## Limits

The source of the data cannot be checked, and they do not fit the description of a randomised study. If the groups differ in smoking, they may also differ in things that were not recorded, such as blood pressure or diet; no adjustment can correct that. The data hold only men between 61 and 65 years and nothing about side effects. This is not medical advice.

## Sources

N. Mantel, W. Haenszel (1959), J. Natl. Cancer Inst. 22, 719–748. S. Greenland, J. M. Robins (1985), Biometrics 41, 55–68 (interval of the risk ratio). J. Robins, N. Breslow, S. Greenland (1986), Biometrics 42, 311–323 (interval of the odds ratio). Data and task: Case Studies I, TU Dortmund, summer 2024.
