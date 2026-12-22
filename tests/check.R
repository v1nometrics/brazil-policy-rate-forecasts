source("scripts/models.R")
raw <- read.csv("data/bcb.csv")
z <- panel(raw)
p <- forecast_path(z)
stopifnot(nrow(p) == 120L, sum(p$change == 0) == 73,
          all(p$train_n == 96:215),
          p$origin[1] == "2015-12-31", p$ibc_month[1] == "2015-09",
          p$focus_date[1] == "2015-11-30", tail(p$month, 1) == "2025-12")
# Missing months should fail before indexing lagged values.
stopifnot(inherits(try(panel(raw[-17, ]), silent = TRUE), "try-error"))
# Perturb the target and every later observation, including the latest
# unavailable BCB releases. Forecasts through the cutoff must be identical.
shock <- raw
for (key in c("selic", "target", "focus_12m", "ibc_sa")) {
  k <- match("2021-10", raw$month) - c(selic = 0, target = 0, focus_12m = 1, ibc_sa = 3)[key]
  shock[k:nrow(raw), key] <- shock[k:nrow(raw), key] + 1
}
q <- forecast_path(panel(shock))
before <- p$month <= "2021-10"
stopifnot(identical(p[before, names(models)], q[before, names(models)]),
          !identical(p$taylor[!before], q$taylor[!before]))
# The lagged level belongs to both specifications, including at prediction time.
for (i in c(1, 70, 120)) {
  fit <- lm(actual ~ last + move + gap + activity, head(z, p$train_n[i]))
  stopifnot(abs(predict(fit, p[i, ]) - p$taylor[i]) < 1e-10)
}
s <- score(p, "all")
stopifnot(max(abs(s$mae_bp - c(26.45833, 29.45790, 28.47230, 29.55901))) < 1e-5,
          abs(s$rmse_bp[4] - 40.91622) < 1e-5,
          all(forecast_path(z, window = 96)$train_n == 96))
cat("Passed: dates, gaps, publication lags, future perturbation, algebra, scores.\n")
