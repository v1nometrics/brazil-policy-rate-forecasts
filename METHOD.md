# Forecast design

## What the model predicts

Brazil’s central bank uses its [benchmark interest rate](https://www.bcb.gov.br/en/monetarypolicy) to steer inflation toward its target. The bank’s Monetary Policy Committee (Copom) sets a target for the Selic, the rate on overnight loans between banks secured by Brazilian government bonds.

At the end of each calendar month, I predict the **Selic target in force on the last day of the following month** (month t), expressed as an annual percentage rate. Since 2006, Copom has held eight regular meetings per year (roughly every 45 days), so four calendar months each year have no new decision taking effect. A decision announced on the last day of one month can also take effect on the first business day of the next. None of the forecasts round to standard policy increments, and they say nothing about what rate the committee should set.

There are five main forecasts. The benchmark repeats the previous rate. The next three reproduce the monthly setup from my 2024 undergraduate exercise, using ordinary least squares (OLS) on all calendar months without a meeting schedule. The fifth incorporates the Copom meeting calendar directly into estimation and prediction.

```text
Monthly-blind models (all calendar months):
  Δi[t] = a + b i[t−1] + c Δi[t−1] + d gap[t] + e activity[t] + error[t]
  forecast[t] = i[t−1] + predicted Δi[t]

Calendar-aware model (calendar):
  if has_meeting[t] == 0: forecast[t] = i[t−1]
  if has_meeting[t] == 1: Δi[t] = a + b i[t−1] + c meeting_move[t] + d gap[t] + error[t]
                          fitted only on prior months s < t with has_meeting[s] == 1
```

- **history** uses the first two monthly regressors. **focus** adds the inflation gap. **taylor** adds activity.
- **calendar** uses the binary indicator `has_meeting[t]` (whether a Copom decision’s effective period begins in month t) alongside rate history and the inflation gap. In months without a decision taking effect, it repeats `i[t−1]`. In months with a decision taking effect, it estimates OLS on prior meeting months only (avoiding attenuation from structural calendar zeros) and replaces the previous calendar month’s change `Δi[t−1]` with `meeting_move[t]`, the rate change `i[s] − i[s−1]` at the most recent prior meeting month `s ≤ t−1`. No target values or post-origin announcements from `copom.csv` enter the forecast: all rate inputs come strictly from `bcb.csv` up to month `t−1`. Adding `activity` to this calendar specification (`calendar_activity` in [scores.csv](results/scores.csv)) yields 11.42 bp across all 120 months and 17.28 bp in the 73 decision months, slightly worse than `calendar` without activity (11.33 and 17.08 bp).
- **gap** measures how far expected inflation is above or below target. The central bank’s Focus survey collects market participants’ forecasts for Brazil’s broad consumer price index (IPCA). I use the last smoothed median forecast for inflation over the next 12 months in month t−2 and subtract the target midpoint in force in t−1. The extra month avoids treating a late survey as instantly public. This is a pressure indicator. Before the continuous target in 2025, the calendar-year target and the rolling survey had different horizons. The benchmark deliberately does not splice in future targets.
- **activity** uses the central bank’s monthly index of Brazilian economic activity (IBC-Br). I fit a linear trend to the log of the seasonally adjusted index over the 36 months ending in t−4 and multiply the final residual by 100. Each trend is fitted anew. This is a backward-looking activity proxy, not an official output gap. The three-month buffer relative to the origin addresses publication delay but cannot remove subsequent revisions to historical data.

## Timing and scores

The first estimation uses January 2008 through December 2015 (96 calendar months, containing 64 Copom decisions). The training sample expands by one month at a time through November 2025. All 120 forecasts cover January 2016 through December 2025. The 2004–07 rows provide history for transformations and initial meeting lags. This is a retrospective, pseudo-out-of-sample exercise. Specifications and the test interval were chosen after the period ended. There was no live forecast or untouched prospective holdout.

The prediction table contains the forecast month, origin, dates of Focus and IBC-Br inputs, observed rate, last rate, previous monthly move, gap, activity, observed change, meeting indicator, previous meeting move, training count and four fitted forecasts (`history`, `focus`, `taylor`, `calendar`). Errors are forecast minus actual, expressed in basis points (bp). One percentage point equals 100 bp. Mean absolute error (MAE) averages the size of the misses regardless of direction. Root mean squared error (RMSE) takes the square root after averaging squared errors. Bias is the signed mean. Rows are equally weighted. All regressions use OLS even for the MAE comparison.

The [score table](results/scores.csv) also tests a rolling eight-year estimation window (`rolling_96`), a one-month additional delay on IBC-Br (`older_activity`) and adding `activity` to the calendar specification (`calendar_activity` and `decision_calendar_activity`). Across all checks, `calendar` achieves the lowest MAE and RMSE. Annual and changed/unchanged groups describe the finished forecasts after the fact.

[Paired contrasts](results/contrasts.csv) subtract each reference model’s monthly absolute loss from the comparison model’s, then average. Approximate 95% normal intervals use a Bartlett long-run variance with six lags and denominator n for every autocovariance. For `taylor` versus `focus` (monthly blind) the difference is +1.09 bp (−0.49 to +2.66). For `calendar` versus `last` (no change) the difference is −15.13 bp (−25.77 to −4.49), and versus `focus` (monthly blind) −17.14 bp (−26.83 to −7.45). These intervals are descriptive and do not account for model selection, data revisions or structural breaks.

The R² illustration uses January 2008 through December 2025 in sample on the 216 monthly observations. Adding the previous rate back to the response adds one to its coefficient because the regressor is already in the design, leaving residuals unchanged (98.84% for level versus 29.52% for monthly change, both with RMSE 37.07 bp). The original undergraduate specifications changed multiple things at once; their rounded R² values are historical context only.

## Calendar windows and schedule assumptions

I also audit the finished predictions against the observed [decision history](data/copom.csv) using both announcement and effective dates from the [central bank records](https://www.bcb.gov.br/controleinflacao/historicotaxasjuros). For instance, the decision announced after market close on 31 January 2024 took effect on 1 February; `calendar` still forecasts February 2024 from `i[t−1]` without reading that evening announcement, keeping its rate information set identical to `last`.

- **effective** includes all 80 months in 2016–2025 with a decision taking effect. Each of these targets agrees with the month-end value in the central bank’s target rate series (SGS 432). No target changed in the remaining 40 months.
- **decision** requires the announcement to fall strictly after the forecast origin and the decision to take effect by the end of the forecast month. This leaves 73 observations (43 rate changes and 30 holds) where a policy decision was genuinely open during the month. This differs from selecting months by the realized rate change.
- In the predictions file, `decision_date` and `effective_date` are `NA` if no decision took effect in the month. `decision_window` flags the 73-month sample.

Across all 120 months, `calendar` reduces MAE by `100 × (1 − 11.3289390 / 26.4583333) = 57.2%` relative to `last` (11.33 versus 26.46 bp). Within the 73 `decision` months, even the monthly-blind `focus` model reduces MAE by `20.4%` relative to `last` (32.16 versus 40.41 bp), while `calendar` reduces MAE by `100 × (1 − 17.0827170 / 40.4109589) = 57.7%` relative to `last` (17.08 versus 40.41 bp).

Under Copom regulations, the central bank publishes the annual schedule of its eight ordinary meetings in June of the preceding year, and every year from 2006 through 2025 had exactly eight meetings with no extraordinary sessions. Even so, `data/copom.csv` uses the realized effective dates from the central bank’s historical table rather than archived vintage press releases.

## Data

Central Bank of Brazil (Banco Central do Brasil, BCB), monthly extract for January 2004 through December 2025, retrieved 22 December 2026. Data and derived tables are attributed to BCB under [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). The extract selects monthly observations and joins these sources:

- [SGS 432](https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom), last daily target of the month. Dates are verified against calendar ends.
- [SGS 24364](https://dadosabertos.bcb.gov.br/dataset/24364-indice-de-atividade-economica-do-banco-central-ibc-br---com-ajuste-sazonal), monthly IBC-Br with seasonal adjustment.
- [Focus](https://dadosabertos.bcb.gov.br/dataset/expectativas-mercado), ExpectativasMercadoInflacao12Meses, IPCA, baseCalculo 0, Suavizada S. Last available observation in each month, median in percent.
- [Copom decisions](https://www.bcb.gov.br/api/servico/sitebcb/historicotaxasjuros), meetings 92–275 (effective January 2004 through December 2025). Dates refer to the decision and to the start of its effective period.
- [Inflation targets](https://www.bcb.gov.br/controleinflacao/historicometas), annual midpoint, transcribed in the collector. Only 2007 onward is included. The model first uses December 2007.

To compare a later BCB extract with the frozen one, use Python 3.10+ and curl. Run from the repository root. Inspect differences before substituting a later vintage.

```sh
python3 scripts/collect.py > /tmp/selic-refresh.csv
diff -u data/bcb.csv /tmp/selic-refresh.csv
python3 scripts/copom.py > /tmp/selic-calendar.csv
diff -u data/copom.csv /tmp/selic-calendar.csv
```
