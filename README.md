# Forecasting Brazil’s benchmark interest rate

[Interactive note](https://v1torres.dev/blog/selic) · [Português](LEIA-ME.md) · [Español](https://v1torres.dev/es/blog/selic)

In October 2021, Brazil’s central bank raised its benchmark rate from 6.25% to 7.75%. When I ran my model on historical data, it predicted another rise in November, to 8.41%. The bank’s rate-setting committee didn’t even meet that month.

In Brazil, that benchmark is known as the **Selic**. The [central bank](https://www.bcb.gov.br/en/monetarypolicy) sets a target for the interest rate banks charge each other on overnight loans backed by government bonds. That target influences what households and businesses pay to borrow.

I used R to reconstruct ten years of monthly forecasts. **Could I predict the target at the end of the next month more accurately than someone who always guessed “no change”?**

## What the calendar changes

From 2016 through 2025, the target stayed put in 73 of 120 months. Predicting no change gave the smallest average miss at **26.46 basis points**. For scale, October’s rise of 1.5 percentage points was 150 basis points.

I compared that forecast with three models. The first used the previous rate and its most recent move. The second added how far economists’ inflation forecasts were from Brazil’s inflation target. The third also used a measure of economic activity.

![Brazil’s benchmark rate, 2016–2025. No change had the lowest mean absolute error. Rate history and the inflation outlook had the lowest root mean squared error.](results/errors.svg)

The committee normally meets eight times a year. A monthly forecast gets credit for predicting no change even in months with no meeting. So I took the same forecasts and scored just the months when a decision was both announced and took effect.

**The ranking flipped.** Rate history and the inflation outlook gave the smallest average miss at **32.16 basis points**, compared with **40.41** for no change. Of [80 decisions](data/copom.csv) that took effect during the study, seven were already public at the forecast date. The remaining 73 included 43 changes and 30 holds. I used the calendar only after making the forecasts. [Check the selection](METHOD.md#the-calendar-check).

## How much does a big miss matter?

In October the model with all three inputs predicted 6.74%. It missed by 101 basis points, compared with 150 for no change. In November it missed by 66 while no change was exactly right.

Over all 120 months, giving more weight to large misses also changed the winner. Rate history and the inflation outlook had the lowest root mean squared error at **40.14 basis points**, against **47.27** for no change. Adding economic activity made both scores slightly worse in this sample.

[Monthly predictions](results/predictions.csv) · [Scores by year and sensitivity checks](results/scores.csv) · [Method and sources](METHOD.md)

## Reproduce offline

From the repository root, with base R (tested on 4.5.3):

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

The first command rebuilds the figure and all four result tables from a [frozen monthly extract](data/bcb.csv). The second tests the timing of inputs, perturbs future observations and checks numerical results. Refreshing the source data is optional.

## Why R² fell

This started with a puzzle from my 2024 econometrics class at the Federal University of Paraíba in Brazil. Why did my model seem to fit so much worse when I switched from the interest rate to its monthly change?

In a fresh experiment, I kept the same months and predictors, including the previous rate. The share of variation explained by the model (R²) fell from **98.84%** to **29.52%**. The errors were identical. Monthly changes simply varied much less than the rate itself, so the same errors accounted for a larger share of the variation. [Compare the two fits](results/fit.csv).

The forecasting test above is a separate, retrospective exercise. I chose the models and dates after seeing the series. The activity data include later revisions, so the test cannot fully recreate what a forecaster knew at the time.

[Vinícius Torres](https://v1torres.dev/readme) · Data from Brazil’s central bank (Banco Central do Brasil). [Source attribution and database terms](METHOD.md#data).
