# The same typefaces and line markers as the interactive research note.
comparison <- function(scores) {
  rows <- scores[scores$group == "all", ]
  stopifnot(identical(rows$model, c("last", "history", "focus", "taylor", "calendar")))
  labels <- c("no change", "rate history", "history + inflation outlook",
              "history + outlook + activity", "history + outlook + calendar")
  fonts <- readLines("assets/fonts.css", warn = FALSE)
  license <- readLines("assets/OFL.txt", warn = FALSE)
  out <- c('<svg xmlns="http://www.w3.org/2000/svg" width="780" height="381" viewBox="0 0 780 381" role="img" aria-labelledby="title summary">',
    '<title id="title">Forecast errors for Brazil’s benchmark interest rate in basis points, 2016–2025</title>',
    '<desc id="summary">Incorporating the Copom policy calendar alongside rate history and the inflation outlook cuts both error measures by more than half.</desc>',
    '<metadata><![CDATA[', license, ']]></metadata>', '<style>', fonts,
    "text{font:400 16px Geist,sans-serif;fill:#fbfaf2} .meta,.value{font:400 14px 'Geist Mono',monospace;fill:#bdcad5}",
    ".best{fill:#96d3ff} .axis{stroke:#536473} .rule{stroke:#536473;stroke-dasharray:1 3}</style>",
    '<rect width="780" height="381" fill="#000000"/>',
    '<text x="24" y="34" class="meta">Brazil’s benchmark interest rate · 2016–2025</text>',
    '<text x="756" y="34" text-anchor="end" class="meta">120 months · basis points</text>',
    '<path d="M24 54H756M24 329H756" class="axis"/>',
    '<text x="252" y="84">mean absolute error</text>',
    '<text x="522" y="84">root mean squared error</text>')
  for (j in 1:5) {
    y <- 121 + 45 * (j - 1)
    if (j > 1) out <- c(out, sprintf('<path d="M24 %dH756" class="rule"/>', y - 22))
    out <- c(out, sprintf('<text x="24" y="%d">%s</text>', y + 5, labels[j]))
    for (i in 1:2) {
      x <- c(252, 522)[i]
      v <- rows[[c("mae_bp","rmse_bp")[i]]]
      best <- j == which.min(v)
      ink <- if (best) "#96d3ff" else "#bdcad5"
      stopifnot(all(v >= 0 & v <= 50))
      out <- c(out, sprintf('<g transform="translate(%d,%d)">', x, y),
        '<path d="M0 0H165" class="axis"/>',
        sprintf('<path d="M0 0H%.2f" stroke="%s" stroke-width="2"/>', v[j]*3.3, ink),
        sprintf('<circle cx="%.2f" r="4" stroke="%s" stroke-width="2" fill="%s"/>',
                v[j]*3.3, ink, if (best) ink else "#000000"),
        sprintf('<text x="234" y="5" text-anchor="end" class="value%s">%.2f</text></g>',
                if (best) " best" else "", v[j]))
    }
  }
  writeLines(c(out, '<text x="24" y="360" class="meta">filled dot · lowest error in each column</text>',
               '<text x="756" y="360" text-anchor="end" class="meta">scale · 0–50 bp</text></svg>'),
             "results/errors.svg")
}

# Each mark is one forecast month. Group by effective date, not the rate change.
calendar_figure <- function(p, lang) {
  pt <- lang == "pt"
  title <- if (pt) "Selic · calendário do Copom" else "Brazil’s interest rate decisions"
  labels <- if (pt) c("decisão no mês", "já anunciada", "sem decisão") else
    c("new decision", "already public", "no new decision")
  months <- if (pt) c("jan","fev","mar","abr","mai","jun","jul","ago","set","out","nov","dez") else month.abb
  years <- unique(substr(p$month, 1, 4))
  stopifnot(identical(p$month, sprintf("%s-%02d", rep(years, each = 12), 1:12)))
  kind <- ifelse(is.na(p$effective_date), 3L, ifelse(p$decision_window == 1, 1L, 2L))
  counts <- tabulate(kind, 3)
  marks <- c('<circle r="8" fill="#96d3ff"/>',
             '<rect x="-7" y="-7" width="14" height="14" fill="none" stroke="#fbfaf2" stroke-width="2.5"/>',
             '<path d="M-7 0H7" stroke="#899aa9" stroke-width="3"/>')
  mark <- function(k,x,y) sprintf('<g transform="translate(%d %d)">%s</g>',x,y,marks[k])
  txt <- function(x,y,s,cls="mono",anchor="start")
    sprintf('<text x="%d" y="%d" class="%s" text-anchor="%s">%s</text>',x,y,cls,anchor,s)
  x <- 116 + 51 * (0:11)
  y <- 118 + 31 * (seq_along(years)-1)
  footer <- max(y) + 32
  h <- footer + 62
  out <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="720" height="%d" viewBox="0 0 720 %d" role="img">',h,h),
    paste0('<title>',title,'</title>'), '<metadata><![CDATA[',readLines("assets/OFL.txt",warn=FALSE),']]></metadata>',
    '<style>',readLines("assets/fonts.css",warn=FALSE),
    '.mono{font:400 22px "Geist Mono",monospace;fill:#bdcad5}.head{font:500 26px Geist,sans-serif;fill:#fbfaf2}.key{font:400 20px Geist,sans-serif;fill:#fbfaf2}</style>',
    '<rect width="100%" height="100%" fill="#000000"/>',
    txt(24,40,title,"head"),txt(696,40,paste(range(years),collapse="–"),anchor="end"),
    sprintf('<path d="M24 60H696 M24 %dH696" stroke="#536473"/>',footer),
    txt(x,88,months,anchor="middle"),txt(24,y+6,years),
    mark(kind,rep(x,length(years)),rep(y,each=12)),
    mark(1:3,c(34,264,488),footer+31),
    txt(c(54,284,508),footer+37,paste(counts,labels,sep=" · "),"key"),'</svg>')
  writeLines(out, sprintf("results/calendar-%s.svg",lang))
}
