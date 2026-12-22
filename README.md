# Can a Taylor rule beat last month’s Selic?

[Interactive note](https://v1torres.dev/blog/selic) · [Português](LEIA-ME.md) · [Español](https://v1torres.dev/es/blog/selic)

In 73 of the 120 months from 2016 through 2025, Brazil’s Selic target closed at the previous month’s rate. Predicting no change had a mean absolute error of **26.46 basis points**. A regression that used rate history, expected inflation and activity missed by **29.56**.

The ranking changes if a few large misses matter more. Under squared loss, the lowest error came from using rate history and inflation expectations alone. Adding the activity proxy made both scores slightly worse in this sample.

![Four models scored over the same months. Last rate wins on MAE and rate history plus Focus wins on RMSE.](results/errors.svg)

[Monthly predictions](results/predictions.csv) · [Scores by year and sensitivity checks](results/scores.csv) · [Method and sources](METHOD.md)

## Two months tell the story

In October 2021, the target rose from 6.25% to 7.75%. The full model predicted 6.74%, missing by 101 basis points. Holding at 6.25% missed by 150. In November the target stayed at 7.75%. The full model predicted 8.41%. The same tendency to anticipate a move helped in October and cost 66 basis points in November.

Across the 47 months when the rate moved, the full model cut mean absolute error from 67.55 to 50.78 basis points. Across the other 73, it gave up 15.90 points on average. These groups are known only after the outcome. They cannot be used to pick a forecast in advance.

## How much does the calendar matter?

Repeating the rate gets a free pass in months when no decision takes effect. I checked the [80 effective dates](data/copom.csv) for 2016–25. Seven decisions had already been announced by the forecast date. That leaves 73 months in which the decision was both announced and took effect during the forecast month.

For those months, rate history plus Focus had the lowest mean absolute error at **32.16 basis points**, against **40.41** for repeating the rate. The sample includes 43 changes and 30 holds. The count of 73 is coincidentally the same as the number of holds in the full sample. I applied the calendar after generating all forecasts. [Check the selection](METHOD.md#the-calendar-check).

## Reproduce offline

From the repository root, with base R (tested on 4.5.3):

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/check.R
```

The first command rebuilds the figure and all four result tables from a [frozen monthly extract](data/bcb.csv). The second tests the timing of inputs, perturbs future observations and checks numerical results. Refreshing the source data is optional.

## Why the R² changed

I started with a question from my 2024 econometrics coursework at UFPB. Why did the fit deteriorate when I switched from interest rates to changes in rates? This is a new experiment. Holding the sample and regressors fixed, including the previous rate, I get an R² of **98.84%** in levels and **29.52%** in changes. The fitted errors are identical. The two regressions divide the same residual sum of squares by different total sums of squares. [Check both fits](results/fit.csv).

The forecasting exercise is separate. It estimates the next month-end target, including months without a policy meeting. It uses revised activity data and does not reconstruct historical information sets in full. It cannot tell us what the policy rate should have been.

[Vinícius Torres](https://v1torres.dev/readme) · Data from Banco Central do Brasil. [Source attribution and database terms](METHOD.md#data).
