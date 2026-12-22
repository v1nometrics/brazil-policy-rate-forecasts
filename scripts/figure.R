# Standalone figure, with selectable text and no graphics packages.
comparison <- function(scores) {
  rows <- scores[scores$group == "all", ]
  labels <- c("Repeat last rate", "Rate history", "+ Focus inflation gap", "+ Activity (full model)")
  out <- c('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 350" role="img" aria-labelledby="title summary">',
    '<title id="title">Forecast errors in basis points, 2016–2025</title>',
    '<desc id="summary">Repeating the last rate has the smallest mean absolute error. Adding Focus to rate history has the smallest root mean squared error.</desc>',
    '<rect width="920" height="350" fill="#f3f2ea"/>',
    '<g fill="#183b39" font-family="Arial, sans-serif">',
    '<text x="28" y="38" font-size="21">Brazil  /  One month ahead</text>',
    '<text x="892" y="38" text-anchor="end" font-family="monospace" font-size="15">120 forecasts   ·   2016–25</text>',
    '<path d="M28 58H892M28 287H892" stroke="#93a49c"/>',
    '<g font-size="17"><text x="266" y="93">Mean absolute error</text><text x="595" y="93">Root mean squared error</text>')
  for (j in 1:4) {
    y <- 132 + 43 * (j - 1)
    out <- c(out, sprintf('<text x="28" y="%d">%s</text>', y, labels[j]))
    for (i in 1:2) {
      x <- c(266,595)[i]
      v <- rows[[c("mae_bp","rmse_bp")[i]]]
      shade <- if (j == which.min(v)) "#006954" else "#98afa6"
      out <- c(out, sprintf('<rect x="%d" y="%d" width="%.2f" height="14" fill="%s"/>', x,y-13,4.6*v[j],shade),
               sprintf('<text x="%d" y="%d" text-anchor="end" font-family="monospace">%.2f</text>',x+294,y,v[j]))
    }
  }
  writeLines(c(out, '</g><text x="28" y="323" font-size="15">Basis points  ·  Dark bars mark the lowest error in each column. Both scales start at zero.</text></g></svg>'),
             "results/errors.svg")
}
