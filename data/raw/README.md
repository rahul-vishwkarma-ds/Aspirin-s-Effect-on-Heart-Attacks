# Data

`Aspirin.csv`: 20,021 men, one row per participant, values separated by semicolons. Unchanged since the course.

| Column | Meaning | Values |
|---|---|---|
| `Id` | Number of the participant | 1 to 20021 |
| `Group` | Tablet every two days, for five years | `Aspirin`, `Placebo` |
| `HeartAttack` | Heart attack during the study | `Yes`, `No` |
| `Smoker` | Smoker | `Yes`, `No` |
| `Age` | Age in years | 61 to 65 |

**Origin.** The file belongs to an assignment of the course Case Studies I (TU Dortmund, summer 2024,
[`docs/assignment.pdf`](../../docs/assignment.pdf)). The assignment describes an unpublished double-blind study from 1993 in which the
tablets were given out at random. No source is named, so this cannot be checked. Do not read the results as medical evidence.

**Quality.** No value is missing and no participant appears twice. But the two groups do not fit the description: 14.7 % of the
aspirin group smoke and 25.5 % of the placebo group. Groups of this size that are formed at random practically never differ so
much (chi-squared test: p = 5e-81). In age, the groups match (p = 0.68). Side effects of aspirin were not recorded.
