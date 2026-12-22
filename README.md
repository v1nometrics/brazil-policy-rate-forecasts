# What makes Brazil’s benchmark interest rate predictable?

In a 2024 undergraduate econometrics script, I modeled Brazil’s benchmark interest rate (**Selic**) as an ordinary monthly series, as if it could move every calendar month. Since 2006, however, the central bank’s rate-setting committee (**Copom**) has met **eight times a year**: in **40 of the 120 months** from 2016 through 2025, no new decision took effect. Building that meeting schedule directly into estimation and forecasting cut mean absolute error from **28.47 to 11.33 basis points** across all 120 months — less than half the error of always predicting “no change” (**26.46**).

[Explore the forecasts](https://v1torres.dev/blog/selic) · [Data and methods](METHOD.md) · [Português](LEIA-ME.md) · [Nota en español](https://v1torres.dev/es/blog/selic)

[![Brazil’s policy calendar, 2016–2025. Circles mark 73 decisions announced and effective in the same month. Squares mark seven announced earlier. Dashes mark 40 months with no decision taking effect.](results/calendar-en.svg)](results/calendar-en.svg)

[Brazil’s central bank](https://www.bcb.gov.br/en/monetarypolicy) sets a target for the Selic, the rate banks charge each other on overnight loans backed by government bonds. The target stays in force between decisions. At each month-end, I used R to forecast the target in force at the end of the following month from January 2016 through December 2025.

## What changes when the calendar enters the model

Ignoring the meeting calendar hurts in both directions. In November 2021, when Copom held no meeting, the monthly regression predicted another hike to **8.41%** while the target stayed at **7.75%**. In December 2021, when Copom met again and raised the target to **9.25%**, the monthly spreadsheet read empty November as a zero move and predicted only **7.94%** with inflation expectations (**8.02%** with economic activity). The calendar-aware model held **7.75%** in November and, carrying the 150-basis-point hike from October’s meeting, predicted **9.19%** for December.

I compared the monthly-blind regressions and the calendar-aware specification over **all 120 months** and across the **73 decision months** marked with circles (43 changes and 30 holds, excluding the 40 months with no decision taking effect and the seven decisions already announced on the final day of the previous month, such as January 31, 2024 for February 1). The table reports mean absolute error in basis points (100 basis points = 1 percentage point).

| Forecast | All 120 months | 73 decision months |
| --- | ---: | ---: |
| No change | 26.46 | 40.41 |
| Rate history | 29.46 | 34.91 |
| History + inflation outlook | 28.47 | 32.16 |
| History + outlook + economic activity | 29.56 | 34.27 |
| History + outlook + policy calendar | **11.33** | **17.08** |

Without the calendar, every monthly regression lost over the full 120 months to simply repeating the previous rate (26.46), even though rate history plus Focus inflation expectations already beat “no change” inside the 73 decision months (32.16 versus 40.41, a 20.4% reduction). Putting the schedule into the forecast — repeating the rate in the 40 non-meeting months, fitting OLS only on meeting months and measuring momentum from the **last Copom decision** — lowered error **57.2%** below “no change” across all 120 months (11.33) and **57.7%** across the 73 decision months (17.08).

Under root mean squared error, which penalizes large misses more heavily, the calendar-aware Focus specification also led across all 120 months (**17.98 basis points**, against **40.14** for monthly-blind History + outlook and **47.27** for no change). Adding the central bank’s economic activity index (IBC-Br) to the calendar model gave 11.42 basis points across all 120 months and 17.28 across the 73 decision months.

[Compare both measures](results/errors.svg) · [Monthly forecasts](results/predictions.csv) · [Annual results and sensitivity checks](results/scores.csv)

## How the study began

In 2024 I studied econometrics with Professor Sinézio at the Federal University of Paraíba in Brazil. He was one of the best teachers I had as an economics student. My R script from his class contained a question about a drop in R² and, on line 341, a plan to test the model on data it hadn’t seen.

In a [controlled comparison](results/fit.csv) across the 216 months from 2008 through 2025, switching from the rate level to its monthly change brought R² down from **98.84% to 29.52%** while leaving every monthly residual identical, because the previous rate was already a predictor in both regressions. Taking the exercise out of sample exposed what the undergraduate script had overlooked: Brazil’s policy rate moves on the rhythm of Copom meetings, not calendar months.

All five forecasts observe the exact same Selic series through the previous month-end; the calendar model reads no future rates or post-close announcements. Brazil’s central bank publishes its eight annual regular meeting dates in June of the prior year (and held eight meetings every year from 2006 through 2025), though the script uses realized effective dates from the bank’s historical table and the activity series includes later revisions. [Read the timing assumptions and limitations](METHOD.md#calendar-windows-and-schedule-assumptions).

## Reproduce the study

Run these commands from the repository root with base R (tested with 4.5.3). The [monthly data](data/bcb.csv) and [decision dates](data/copom.csv) are included for offline use.

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

The first command rebuilds the figures and four result tables. The second checks input dates, perturbs future observations to test for leakage and verifies the numbers in both READMEs.

[Vinícius Torres](https://v1torres.dev/readme) · [Central Bank of Brazil data and attribution](METHOD.md#data)
