source("scripts/models.R")
raw <- read.csv("data/bcb.csv")
meetings <- read.csv("data/copom.csv")
z <- panel(raw, meetings)
p <- forecast_path(z)
stopifnot(nrow(meetings) == 184L, nrow(p) == 120L, sum(p$change == 0) == 73L,
          sum(p$has_meeting == 1L) == 80L, sum(p$has_meeting == 0L) == 40L,
          all(p$calendar[p$has_meeting == 0L] == p$last[p$has_meeting == 0L]),
          all(p$train_n == 96:215),
          p$origin[1] == "2015-12-31", p$ibc_month[1] == "2015-09",
          p$focus_date[1] == "2015-11-30", tail(p$month, 1) == "2025-12")
# Missing months should fail before indexing lagged values.
stopifnot(inherits(try(panel(raw[-17, ], meetings), silent = TRUE), "try-error"))
# Perturb the target and every later observation, including the latest
# unavailable BCB releases. Forecasts through the cutoff must be identical,
# including the calendar-aware specification.
shock <- raw
for (key in c("selic", "target", "focus_12m", "ibc_sa")) {
  k <- match("2021-10", raw$month) - c(selic = 0, target = 0, focus_12m = 1, ibc_sa = 3)[key]
  shock[k:nrow(raw), key] <- shock[k:nrow(raw), key] + 1
}
q <- forecast_path(panel(shock, meetings))
before <- p$month <= "2021-10"
fitted_cols <- c(names(models), "calendar")
stopifnot(identical(p[before, fitted_cols], q[before, fitted_cols]),
          !identical(p$taylor[!before], q$taylor[!before]),
          !identical(p$calendar[!before], q$calendar[!before]))
# After an empty month (Nov 2021), monthly move is zero while meeting_move retains Oct 2021's +1.50 hike.
dec21 <- p[p$month == "2021-12", ]
nov21 <- p[p$month == "2021-11", ]
stopifnot(nov21$has_meeting == 0L, nov21$calendar == 7.75,
          dec21$move == 0, abs(dec21$meeting_move - 1.5) < 1e-12,
          abs(round(dec21$calendar, 2) - 9.19) < 1e-12)
# The lagged level belongs to both specifications, including at prediction time.
for (i in c(1, 70, 120)) {
  fit <- lm(actual ~ last + move + gap + activity, head(z, p$train_n[i]))
  stopifnot(abs(predict(fit, p[i, ]) - p$taylor[i]) < 1e-10)
}
s <- score(p, "all")
stopifnot(max(abs(s$mae_bp - c(26.45833, 29.45790, 28.47230, 29.55901, 11.32894))) < 1e-5,
          max(abs(s$rmse_bp - c(47.26918, 43.46690, 40.14484, 40.91622, 17.98085))) < 1e-5,
          all(forecast_path(z, window = 96)$train_n == 96))
cat("Passed: dates, gaps, publication lags, future perturbation, algebra, scores.\n")
audit <- calendar_audit(p, meetings)
observed <- audit[audit$decision_window == 1, ]
stopifnot(nrow(observed) == 73,
          sum(observed$change != 0) == 43,
          sum(!is.na(audit$decision_date) & audit$decision_date <= audit$origin) == 7,
          audit$decision_window[audit$month == "2024-02"] == 0,
          audit$decision_window[audit$month == "2021-10"] == 1,
          identical(audit[names(p)], p),
          inherits(try(calendar_audit(p, rbind(meetings, meetings[180, ])), silent = TRUE), "try-error"))
window_scores <- score(observed, "decision")
stopifnot(max(abs(window_scores$mae_bp - c(40.41096, 34.90807, 32.16273, 34.26870, 17.08272))) < 1e-5,
          max(abs(window_scores$rmse_bp - c(58.81245, 50.23868, 44.94398, 45.98905, 21.77871))) < 1e-5)
cat("Passed: effective dates, prior announcements, decision window and scores.\n")

# The two README columns use the same five forecasts across all 120 months and the 73 decision months.
no_decision <- audit[is.na(audit$effective_date), ]
mae_all <- setNames(s$mae_bp, s$model)
mae_dec <- setNames(window_scores$mae_bp, window_scores$model)
stopifnot(nrow(no_decision) == 40L, all(no_decision$actual == no_decision$last),
          round(100 * (1 - mae_dec[["focus"]] / mae_dec[["last"]]), 1) == 20.4,
          round(100 * (1 - mae_all[["calendar"]] / mae_all[["last"]]), 1) == 57.2,
          round(100 * (1 - mae_dec[["calendar"]] / mae_dec[["last"]]), 1) == 57.7)
for (doc in c("README.md", "LEIA-ME.md")) {
  lines <- grep("^\\| ", readLines(doc, encoding = "UTF-8"), value = TRUE)
  cells <- strsplit(gsub("[*]", "", lines[-c(1, 2)]), "|", fixed = TRUE)
  expected <- cbind(s$mae_bp, window_scores$mae_bp)
  published <- t(vapply(cells, function(row) as.numeric(chartr(",", ".", row[3:4])), numeric(2)))
  stopifnot(identical(unname(published), round(expected, 2)))
}
cat("Passed: published calendar comparison in both languages.\n")

# Read the actual marks in chronological order, independently of the renderer.
expected_marks <- ifelse(is.na(audit$effective_date), "path",
                         ifelse(audit$decision_date <= audit$origin, "rect", "circle"))
for (lang in c("en", "pt")) {
  svg <- readLines(sprintf("results/calendar-%s.svg", lang), encoding = "UTF-8")
  marks <- grep("^<g transform=", svg, value = TRUE)
  stopifnot(length(marks) == nrow(audit) + 3L,
            identical(sub("^<g [^>]+><([a-z]+).*", "\\1", head(marks, nrow(audit))), expected_marks))
}
err_svg <- readLines("results/errors.svg", encoding = "UTF-8")
stopifnot(length(grep("^<g transform=", err_svg)) == 10L)
cat("Passed: both calendars and five-row error figure match computed results.\n")
