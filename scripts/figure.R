# The same typefaces, ink and line markers as the interactive research note.
comparison <- function(scores) {
  rows <- scores[scores$group == "all", ]
  stopifnot(identical(rows$model, c("last", "history", "focus", "taylor")))
  labels <- c("no change", "rate history", "history + inflation outlook", "history + outlook + activity")
  fonts <- readLines("assets/fonts.css", warn = FALSE)
  license <- readLines("assets/OFL.txt", warn = FALSE)
  out <- c('<svg xmlns="http://www.w3.org/2000/svg" width="780" height="336" viewBox="0 0 780 336" role="img" aria-labelledby="title summary">',
    '<title id="title">Forecast errors for Brazil’s benchmark interest rate in basis points, 2016–2025</title>',
    '<desc id="summary">Predicting no change has the lowest mean absolute error. Rate history plus the inflation outlook has the lowest root mean squared error.</desc>',
    '<metadata><![CDATA[', license, ']]></metadata>', '<style>', fonts,
    "text{font:400 16px Geist,sans-serif;fill:#fbfaf2} .meta,.value{font:400 14px 'Geist Mono',monospace;fill:#bdcad5}",
    ".best{fill:#96d3ff} .axis{stroke:#536473} .rule{stroke:#536473;stroke-dasharray:1 3}</style>",
    '<rect width="780" height="336" fill="#101820"/>',
    '<text x="24" y="34" class="meta">Brazil’s benchmark interest rate · 2016–2025</text>',
    '<text x="756" y="34" text-anchor="end" class="meta">120 months · basis points</text>',
    '<path d="M24 54H756M24 284H756" class="axis"/>',
    '<text x="240" y="84">mean absolute error</text>',
    '<text x="516" y="84">root mean squared error</text>')
  for (j in 1:4) {
    y <- 121 + 45 * (j - 1)
    if (j > 1) out <- c(out, sprintf('<path d="M24 %dH756" class="rule"/>', y - 22))
    out <- c(out, sprintf('<text x="24" y="%d">%s</text>', y + 5, labels[j]))
    for (i in 1:2) {
      x <- c(240, 516)[i]
      v <- rows[[c("mae_bp","rmse_bp")[i]]]
      best <- j == which.min(v)
      ink <- if (best) "#96d3ff" else "#bdcad5"
      stopifnot(all(v >= 0 & v <= 50))
      out <- c(out, sprintf('<g transform="translate(%d,%d)">', x, y),
        '<path d="M0 0H170" class="axis"/>',
        sprintf('<path d="M0 0H%.2f" stroke="%s" stroke-width="2"/>', v[j]*3.4, ink),
        sprintf('<circle cx="%.2f" r="4" stroke="%s" stroke-width="2" fill="%s"/>',
                v[j]*3.4, ink, if (best) ink else "#101820"),
        sprintf('<text x="240" y="5" text-anchor="end" class="value%s">%.2f</text></g>',
                if (best) " best" else "", v[j]))
    }
  }
  writeLines(c(out, '<text x="24" y="315" class="meta">filled dot · lowest error in each column</text>',
               '<text x="756" y="315" text-anchor="end" class="meta">scale · 0–50 bp</text></svg>'),
             "results/errors.svg")
}
