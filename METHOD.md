# Forecast design

## What the model predicts

Brazil’s central bank uses its [benchmark interest rate](https://www.bcb.gov.br/en/monetarypolicy) to steer inflation toward its target. The bank’s Monetary Policy Committee (Copom) sets a target for the Selic, the rate on overnight loans between banks secured by Brazilian government bonds.

At the end of each calendar month, I predict the **Selic target in force on the last day of the following month** (month t), expressed as an annual percentage rate. The target can stay in force for several months. A decision announced at the end of one month can also take effect in the next. The forecasts use no meeting calendar or rounding to standard policy increments. They say nothing about what rate the committee should set.

There are four forecasts. The benchmark repeats the previous rate. The other three use ordinary least squares (OLS) with an intercept, adding variables in sequence. The full model borrows the idea behind the Taylor rule that interest rates respond to inflation and economic activity. It also accounts for the rate’s recent history.

```text
Δi[t] = a + b i[t−1] + c Δi[t−1] + d gap[t] + e activity[t] + error[t]
forecast[t] = i[t−1] + predicted Δi[t]
```

- **history** uses the first two regressors. **focus** adds the inflation gap. **taylor** adds activity.
- **gap** measures how far expected inflation is above or below target. The central bank’s Focus survey collects market participants’ forecasts for Brazil’s broad consumer price index (IPCA). I use the last smoothed median forecast for inflation over the next 12 months in month t−2 and subtract the target midpoint in force in t−1. The extra month avoids treating a late survey as instantly public. This is a pressure indicator. Before the continuous target in 2025, the calendar-year target and the rolling survey had different horizons. The benchmark deliberately does not splice in future targets.
- **activity** uses the central bank’s monthly index of Brazilian economic activity (IBC-Br). I fit a linear trend to the log of the seasonally adjusted index over the 36 months ending in t−4 and multiply the final residual by 100. Each trend is fitted anew. This is a backward-looking activity proxy, not an official output gap. The three-month buffer relative to the origin addresses publication delay but cannot remove subsequent revisions to historical data.

## Timing and scores

The first estimation uses January 2008 through December 2015. The training sample expands by one month at a time through November 2025. All 120 forecasts cover January 2016 through December 2025. The 2004–07 rows provide history for transformations. This is a retrospective, pseudo-out-of-sample exercise. Specifications and the test interval were chosen after the period ended. There was no live forecast or untouched prospective holdout.

The prediction table contains the forecast month, origin, dates of Focus and IBC-Br inputs, observed rate, last rate, previous move, gap, activity, observed change, training count and three fitted forecasts. Errors are forecast minus actual, expressed in basis points (bp). One percentage point equals 100 bp. Mean absolute error (MAE) averages the size of the misses regardless of direction. Root mean squared error (RMSE) takes the square root after averaging squared errors. Bias is the signed mean. Rows are equally weighted. The full model uses OLS even for the MAE comparison. A model fitted to conditional medians might fare differently.

The [score table](results/scores.csv) also tests a rolling eight-year estimation window and a one-month additional delay on IBC-Br, separately. Both preserve the MAE advantage of repetition over the full model. Annual and changed/unchanged groups describe the original forecasts after the fact. No group labels enter estimation.

[Paired contrasts](results/contrasts.csv) subtract each reference model’s monthly absolute loss from the full model’s, then average. Approximate 95% normal intervals use a Bartlett long-run variance with six lags and denominator n for every autocovariance. For activity versus Focus alone the difference is +1.09 bp, with interval −0.49 to +2.66. The ranking is descriptive. These intervals do not account for model selection, data revisions or structural breaks.

The R² illustration uses January 2008 through December 2025 in sample. Adding the previous rate back to the response adds one to its coefficient because the regressor is already in the design. This leaves residuals unchanged. That identity need not hold when differencing the regressors too. The original undergraduate specifications changed multiple things at once. Their rounded R² values are historical context only.

## The calendar check

I joined the observed [decision history](data/copom.csv) to the finished predictions using the month in which the target took effect. The [central bank records](https://www.bcb.gov.br/controleinflacao/historicotaxasjuros) give both dates. For instance, the decision announced on 31 January 2024 took effect on 1 February. At the January month-end it was already public.

- **effective** includes all 80 months with a decision taking effect. Each of these targets agrees with the month-end value in the central bank’s target rate series (SGS 432). No target changed in the remaining 40 months.
- **decision** requires the announcement to fall strictly after the forecast origin and the decision to take effect by the end of the forecast month. This leaves 73 observations. Among them, 30 rates held and 43 moved. This differs from selecting months by the realized rate change.
- In the predictions file, `decision_date` and `effective_date` are missing (`NA`) if no decision took effect in the month. `decision_window` flags the second sample.

The relative reduction in mean absolute error is `100 × (1 − 32.1627265 / 40.4109589) = 20.4%` (rounded). Both values come from the `decision` rows of [scores.csv](results/scores.csv). The denominator is the no-change forecast. To isolate the incremental contribution of inflation expectations, compare the model with rate history alone (34.91 bp) with the model that adds the inflation outlook (32.16 bp).

This is a retrospective sensitivity check. I chose it after seeing the initial results. The actual calendar never enters the regressions. A forecast strategy using the schedule as known in advance would require the original calendar releases and subsequent changes.

## Data

Central Bank of Brazil (Banco Central do Brasil, BCB), monthly extract for January 2004 through December 2025, retrieved 22 December 2026. Data and derived tables are attributed to BCB under [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). The extract selects monthly observations and joins these sources:

- [SGS 432](https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom), last daily target of the month. Dates are verified against calendar ends.
- [SGS 24364](https://dadosabertos.bcb.gov.br/dataset/24364-indice-de-atividade-economica-do-banco-central-ibc-br---com-ajuste-sazonal), monthly IBC-Br with seasonal adjustment.
- [Focus](https://dadosabertos.bcb.gov.br/dataset/expectativas-mercado), ExpectativasMercadoInflacao12Meses, IPCA, baseCalculo 0, Suavizada S. Last available observation in each month, median in percent.
- [Copom decisions](https://www.bcb.gov.br/api/servico/sitebcb/historicotaxasjuros), meetings 196–275. Dates refer to the decision and to the start of its effective period.
- [Inflation targets](https://www.bcb.gov.br/controleinflacao/historicometas), annual midpoint, transcribed in the collector. Only 2007 onward is included. The model first uses December 2007.

To compare a later BCB extract with the frozen one, use Python 3.10+ and curl. Run from the repository root. Inspect differences before substituting a later vintage.

```sh
python3 scripts/collect.py > /tmp/selic-refresh.csv
diff -u data/bcb.csv /tmp/selic-refresh.csv
python3 scripts/copom.py > /tmp/selic-calendar.csv
diff -u data/copom.csv /tmp/selic-calendar.csv
```
