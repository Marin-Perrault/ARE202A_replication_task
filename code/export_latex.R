# Export Table 2, Panel A, to LaTeX.
# Called from run.R. No extra R packages required.

# Load regression results
r <- read.csv('results/table2.csv')
stopifnot(all(1:5 %in% r$column))

# Define formatting functions
row <- function(label, values) paste0(paste(c(label, values), collapse=' & '), ' \\\\')
fmt_int <- function(x) formatC(x, format='f', digits=0, big.mark=',')

# Initialize LaTeX table and column headings
lines <- c('\\begin{table}[htbp]', '\\centering',
  '\\caption{Replication of Table 2, Panel A: ERCOT}',
  '\\label{tab:replication}', '\\small', '\\begin{tabular}{lccccc}',
  '\\toprule', row('', rep('Total damage',5)),
  row('', paste0('(',1:5,')')), '\\midrule',
  '\\multicolumn{6}{l}{\\textit{Panel A. ERCOT}} \\\\')

# Format coefficients and standard errors
for (term in c('wind','wind:segmented','segmented')) {
  x <- r[r$term == term, ]; x <- x[match(1:5,x$column), ]
  label <- switch(term, wind='Wind', 'wind:segmented'='Wind $\\times$ Congested', segmented='Congested')
  est <- if (term == 'segmented') fmt_int(x$estimate) else sprintf('%.2f',x$estimate)
  se <- if (term == 'segmented') fmt_int(x$se) else sprintf('%.3f',x$se)
  lines <- c(lines, row(label, est), row('', paste0('(',se,')')), '\\addlinespace')
}

# Add specification indicators, model statistics and table notes
x <- r[r$term=='wind', ]; x <- x[match(1:5,x$column), ]
lines <- c(lines, '\\midrule',
  row('Additional controls', c('N','N','Y','Y','Y')),
  row('Zonal load', c('N','N','N','Y','Y')),
  row('Fully interacted', c('N','N','N','N','Y')),
  row('IV', rep('N',5)),
  '\\midrule', row('Observations', fmt_int(x$N)),
  row('$R^2$',sprintf('%.3f',x$R2)), '\\bottomrule', '\\end{tabular}',
  '\\par\\medskip', '\\begin{minipage}{0.95\\linewidth}\\footnotesize',
  '\\textit{Notes:} Dependent variable: total hourly environmental damages. Standard errors clustered by month-year in parentheses. All models include temporal fixed effects. Column (5) interacts controls and fixed effects with congestion.',
  '\\end{minipage}', '\\end{table}')

# Export the LaTeX table
writeLines(lines,'results/table2.tex')
