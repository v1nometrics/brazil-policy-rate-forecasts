# What makes Brazil’s benchmark interest rate predictable?

In **40 of the 120 months** I studied, no new central bank decision took effect. Carrying the previous month’s rate forward gave an exact forecast in all 40. I used R to study what inflation expectations added when a decision was due.

[Explore the forecasts](https://v1torres.dev/blog/selic) · [Data and methods](METHOD.md) · [Português](LEIA-ME.md) · [Nota en español](https://v1torres.dev/es/blog/selic)

[![Brazil’s policy calendar, 2016–2025. Circles mark 73 decisions announced and effective in the same month. Squares mark seven announced earlier. Dashes mark 40 months with no decision taking effect.](results/calendar-en.svg)](results/calendar-en.svg)

[Brazil’s central bank](https://www.bcb.gov.br/en/monetarypolicy) sets a target for the **Selic**, the rate banks charge each other on overnight loans backed by government bonds. The target stays in force between decisions. At each month-end, I estimated the target for the end of the following month, covering January 2016 through December 2025.

## What the calendar explains

Read the calendar by the month a decision **took effect**. For example, the committee announced a rate cut on January 31, 2024. The cut took effect on February 1, so February gets a square. Anyone forecasting at the end of January already knew the new rate.

I scored the same forecasts over the full decade and again for the 73 months marked with circles. Those decisions included **43 changes and 30 holds**. The table shows mean absolute error in basis points. A hundred basis points equal one percentage point.

| Forecast | All 120 months | 73 decision months |
| --- | ---: | ---: |
| No change | **26.46** | 40.41 |
| Rate history | 29.46 | 34.91 |
| History + inflation outlook | 28.47 | **32.16** |
| History + outlook + economic activity | 29.56 | 34.27 |

For a forecast every month, the previous rate gave the smallest average miss. When a decision was still pending and would take effect that month, the model with rate history and inflation expectations had **20.4% less error than predicting no change**.

How much did the inflation outlook add to rate history? The average miss fell from 34.91 to 32.16 basis points. The extra input was the gap between the median inflation forecast in the central bank’s Focus survey and Brazil’s inflation target.

## What a large miss costs

In October 2021, the bank raised the target from 6.25% to 7.75%. Predicting no change missed the full 150 basis points. The model with all three inputs predicted 6.74%, missing by 101. In November the committee had no meeting. The model predicted another increase to 8.41%. The rate stayed at 7.75%.

Giving large misses more weight changes the result even across all 120 months. The model with rate history and inflation expectations had the lowest root mean squared error, **40.14 basis points** against **47.27** for no change. Adding economic activity made both measures slightly worse in this sample.

[Compare both measures](results/errors.svg) · [Monthly forecasts](results/predictions.csv) · [Annual results and sensitivity checks](results/scores.csv)

## How the study began

In 2024 I studied econometrics with Professor Sinézio at the Federal University of Paraíba in Brazil. He was one of the best teachers I had as an economics student. My R script from his class contained a question about a drop in R² and, on line 341, a plan to test the model on data it hadn’t seen.

I revisited those questions separately. In a [new comparison](results/fit.csv), switching from the rate to its monthly change brought R² down from **98.84% to 29.52%**. The previous rate was already a predictor in both regressions, so the residuals were identical. Monthly changes varied much less than the rate itself.

For the forecasting exercise, I started with eight years of data and refitted the models each month. I used the calendar only to group the finished forecasts. I chose the models and dates after seeing the series, and the activity data include later revisions. The results describe this historical sample. [Read the timing assumptions and limitations](METHOD.md#the-calendar-check).

## Reproduce the study

Run these commands from the repository root with base R (tested with 4.5.3). The [monthly data](data/bcb.csv) and [decision dates](data/copom.csv) are included for offline use.

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

The first command rebuilds the figures and four result tables. The second checks input dates, changes future observations to test for leakage and verifies the numbers in both READMEs.

[Vinícius Torres](https://v1torres.dev/readme) · [Central Bank of Brazil data and attribution](METHOD.md#data)
