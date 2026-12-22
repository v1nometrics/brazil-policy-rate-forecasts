source("scripts/models.R")
raw <- read.csv("data/bcb.csv")
stopifnot(nrow(raw) == 264L)
z <- panel(raw)
p <- calendar_audit(forecast_path(z), read.csv("data/copom.csv"))
yr <- substr(p$month, 1, 4)
scores <- rbind(score(p, "all"), score(p[p$change == 0, ], "unchanged"),
                score(p[p$change != 0, ], "changed"),
                score(p[p$decision_window == 1, ], "decision"),
                score(p[!is.na(p$effective_date), ], "effective"),
                score(forecast_path(z, window = 96), "rolling_96"),
                score(forecast_path(panel(raw, delay = 5)), "older_activity"),
                do.call(rbind, lapply(unique(yr), function(y) score(p[yr == y, ], y))))
diffs <- do.call(rbind, lapply(c("last", "history", "focus"), function(ref) contrast(p, ref)))
# Same regressors, same months, different response. Predictions coincide.
level <- lm(actual ~ last + move + gap + activity, z)
delta <- lm(models$taylor, z)
stopifnot(max(abs(resid(level) - resid(delta))) < 1e-10)
fit <- data.frame(response = c("level", "change"),
                  r2 = c(summary(level)$r.squared, summary(delta)$r.squared),
                  rmse_bp = sapply(list(level, delta), function(m) 100 * sqrt(mean(resid(m)^2))))
save_table <- function(x, file) {
  x[] <- lapply(x, function(col) if (is.numeric(col)) round(col, 7) else col)
  write.csv(x, file.path("results", file), row.names = FALSE, quote = FALSE)
}
dir.create("results", showWarnings = FALSE)
save_table(p, "predictions.csv")
save_table(scores, "scores.csv")
save_table(diffs, "contrasts.csv")
save_table(fit, "fit.csv")
print(fit)
print(scores[1:20, ])
print(diffs)
source("scripts/figure.R")
comparison(scores)

for (lang in c("en", "pt")) calendar_figure(p, lang)
