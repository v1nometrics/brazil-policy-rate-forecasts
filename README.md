# Forecasting Brazil’s benchmark interest rate

[Interactive note](https://v1torres.dev/blog/selic) · [Português](LEIA-ME.md) · [Español](https://v1torres.dev/es/blog/selic)

[Brazil’s central bank](https://www.bcb.gov.br/en/monetarypolicy) sets a target for the **Selic**, the rate banks charge each other on overnight loans backed by government bonds. I used R to reconstruct 120 monthly forecasts from 2016 through 2025. Each forecast estimates the target in force at the end of the following month.

**How hard is it to beat a forecast of no change?** Over the full decade, carrying the previous rate forward gave the smallest average miss. In months when the central bank both announced a decision and put it into effect, rate history and inflation expectations did best.

## What the calendar explains

I scored the same forecasts twice. Each cell shows the mean absolute error in basis points. One hundred basis points equal one percentage point.

| Forecast | All 120 months | 73 decision months |
| --- | ---: | ---: |
| No change | **26.46** | 40.41 |
| Rate history | 29.46 | 34.91 |
| History + inflation outlook | 28.47 | **32.16** |
| History + outlook + economic activity | 29.56 | 34.27 |

In 40 months, no decision took effect. The previous rate was exactly right every time. That regularity matters if you need a forecast at every month-end.

Of the [80 decisions](data/copom.csv) that took effect, seven were already public at the forecast date. The other 73 included **43 changes and 30 holds**. In those months, the model using rate history and the gap between expected inflation and Brazil’s inflation target reduced mean absolute error by **20.4% relative to no change**.

I used the calendar only to group completed forecasts. The comparison describes this sample. It cannot tell us how a strategy using the meeting schedule in advance would perform. [Check the selection and calculation](METHOD.md#the-calendar-check).

## How much does a big miss matter?

In October 2021, Brazil’s central bank raised the target from 6.25% to 7.75%. The model with all three inputs predicted 6.74%, missing by 101 basis points. No change missed by 150. Brazil’s monetary policy committee held no meeting in November. The model predicted 8.41% and the rate stayed at 7.75%.

Over all 120 months, giving more weight to large misses also changed the winner. Rate history and the inflation outlook had the lowest root mean squared error at **40.14 basis points**, against **47.27** for no change. Adding economic activity made both scores slightly worse in this sample.

![Errors over all 120 months. The filled dot marks the smallest error under each measure.](results/errors.svg)

[Monthly predictions](results/predictions.csv) · [Scores by year and sensitivity checks](results/scores.csv) · [Method and sources](METHOD.md)

## Reproduce offline

Run both commands from the repository root. All you need is base R (tested with 4.5.3).

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

The first command rebuilds the figure and all four result tables from a [frozen monthly extract](data/bcb.csv). The second tests the timing of inputs, perturbs future observations and checks numerical results. Refreshing the source data is optional.

## Why R² fell

In 2024 I studied econometrics with Professor Sinézio at the Federal University of Paraíba in Brazil. He was one of the best teachers I had as an economics student. A comment in my R script brought me back to a question from his class. Why did my model seem to fit so much worse when I switched from the interest rate to its monthly change?

In a fresh experiment, I kept the same months and predictors, including the previous rate. The share of variation explained by the model (R²) fell from **98.84%** to **29.52%**. The errors were identical. Monthly changes simply varied much less than the rate itself, so the same errors accounted for a larger share of the variation. [Compare the two fits](results/fit.csv).

The forecasting test above is a separate, retrospective exercise. I chose the models and dates after seeing the series. The activity data include later revisions, so the test cannot fully recreate what a forecaster knew at the time.

[Vinícius Torres](https://v1torres.dev/readme) · Data from Brazil’s central bank (Banco Central do Brasil). [Source attribution and database terms](METHOD.md#data).
