# All row indices refer to the month being predicted (t).
panel <- function(d, meetings = NULL, width = 36L, delay = 4L) {
  months <- seq(as.Date("2004-01-01"), by = "month", length.out = nrow(d) + 1L)
  stopifnot(identical(d$month, format(months[-length(months)], "%Y-%m")),
            all(as.Date(d$selic_date) == months[-1L] - 1L),
            all(substr(d$focus_date, 1, 7) == d$month),
            all(is.finite(d$ibc_sa)), all(d$ibc_sa > 0),
            width >= 12, delay >= 3, width + delay <= 49)
  t <- which(d$month >= "2008-01")
  x <- seq_len(width)
  activity <- vapply(t - delay, function(end) {
    y <- log(d$ibc_sa[end - width + x])
    100 * unname(tail(residuals(lm(y ~ x)), 1))
  }, numeric(1))
  z <- data.frame(month = d$month[t], origin = d$selic_date[t-1],
                  focus_date = d$focus_date[t-2], ibc_month = d$month[t-delay],
                  actual = d$selic[t], last = d$selic[t-1],
                  move = d$selic[t-1] - d$selic[t-2],
                  gap = d$focus_12m[t-2] - d$target[t-1], activity = activity)
  z$change <- z$actual - z$last
  stopifnot(all(is.finite(as.matrix(z[5:10]))))
  if (!is.null(meetings)) {
    eff_month <- substr(meetings$effective_date, 1, 7)
    stopifnot(!anyDuplicated(eff_month), all(eff_month %in% d$month),
              all(as.Date(meetings$decision_date) < as.Date(meetings$effective_date)))
    has_meeting <- as.integer(d$month %in% eff_month)
    meeting_move <- vapply(t, function(idx) {
      prior <- which(has_meeting[seq_len(idx - 1L)] == 1L)
      stopifnot(length(prior) >= 1L)
      s <- tail(prior, 1L)
      stopifnot(s >= 2L)
      d$selic[s] - d$selic[s - 1L]
    }, numeric(1))
    z$has_meeting <- has_meeting[t]
    z$meeting_move <- meeting_move
    stopifnot(all(is.finite(z$meeting_move)))
  }
  z
}

models <- list(history = change ~ last + move,
               focus = change ~ last + move + gap,
               taylor = change ~ last + move + gap + activity)

forecast_path <- function(z, start = "2016-01", window = Inf,
                          calendar_formula = change ~ last + meeting_move + gap) {
  test <- which(z$month >= start)
  stopifnot(length(test) > 0, min(test) > 24, window >= 24)
  out <- z[test, ]
  out$train_n <- pmin(test - 1L, window)
  for (name in names(models)) {
    out[[name]] <- vapply(test, function(i) {
      train <- z[seq(max(1, i - window), i - 1), ]
      fit <- lm(models[[name]], train)
      stopifnot(!anyNA(coef(fit)))
      z$last[i] + as.numeric(predict(fit, z[i, ]))
    }, numeric(1))
  }
  if ("has_meeting" %in% names(z)) {
    out$calendar <- vapply(test, function(i) {
      if (z$has_meeting[i] == 0L) return(z$last[i])
      train <- z[seq(max(1L, i - window), i - 1L), ]
      train <- train[train$has_meeting == 1L, ]
      stopifnot(nrow(train) >= 16L)
      fit <- lm(calendar_formula, train)
      stopifnot(!anyNA(coef(fit)))
      z$last[i] + as.numeric(predict(fit, z[i, ]))
    }, numeric(1))
  }
  out
}

score <- function(p, group) {
  candidates <- intersect(c("last", names(models), "calendar"), names(p))
  do.call(rbind, lapply(candidates, function(name) {
    e <- 100 * (p[[name]] - p$actual)
    data.frame(group, model = name, n = length(e),
               mae_bp = mean(abs(e)), rmse_bp = sqrt(mean(e^2)), bias_bp = mean(e))
  }))
}

# Paired loss difference. Bartlett weights, fixed six monthly lags.
contrast <- function(p, ref, lags = 6L, model = "taylor") {
  x <- 100 * (abs(p[[model]] - p$actual) - abs(p[[ref]] - p$actual))
  n <- length(x)
  u <- x - mean(x)
  v <- sum(u^2)
  for (k in seq_len(lags)) {
    v <- v + 2 * (1 - k/(lags+1)) * sum(head(u, -k) * tail(u, -k))
  }
  se <- sqrt(v) / n
  data.frame(model = model, reference = ref, difference_bp = mean(x), se_bp = se,
             lower = mean(x) - 1.96 * se, upper = mean(x) + 1.96 * se)
}

# Audit decision vs announcement dates against the test window.
calendar_audit <- function(p, meetings) {
  all_keys <- substr(meetings$effective_date, 1, 7)
  stopifnot(!anyDuplicated(all_keys),
            all(as.Date(meetings$decision_date) < as.Date(meetings$effective_date)))
  sub <- meetings[all_keys %in% p$month, ]
  key <- substr(sub$effective_date, 1, 7)
  stopifnot(!anyDuplicated(key), all(key %in% p$month),
            all(sub$target == p$actual[match(key, p$month)]))
  i <- match(p$month, key)
  stopifnot(all(p$change[is.na(i)] == 0))
  p$decision_date <- sub$decision_date[i]
  p$effective_date <- sub$effective_date[i]
  p$decision_window <- as.integer(!is.na(i) & p$decision_date > p$origin)
  p
}
