# Table 2, Panel A, columns 1–5.
# Run from repository root. Base R only.

# Load and check the analysis dataset
d <- read.csv('data/ercot.csv')
stopifnot(!anyNA(d), all(d$segmented %in% c(0,1)))

# Construct temporal fixed effects
d$hm <- interaction(d$hour,d$month,drop=TRUE)
d$my <- interaction(d$month,d$year,drop=TRUE)
d$dow <- factor(d$dow)

# Define control variables for each specification
a <- c('tot_load','fuelratio')
b <- c('TempCelsius','spp_wind','spp_load')
c <- c('load_h','load_n','load_s','load_w','fuelratio',b)
controls <- list(character(0),a,c(a,b),c,c)

results <- list()

# Estimate the five OLS specifications
for (j in 1:5) {

  # Scale continuous controls for numerical stability
  z <- controls[[j]]
  for (v in z) d[[paste0(v,'_s')]] <- d[[v]] / sd(d[[v]])
  z <- paste0(z,'_s')[seq_along(z)]

  # Include linear and quadratic controls
  rhs <- paste(c('hm','my','dow',z,paste0('I(',z,'^2)')[seq_along(z)]),collapse=' + ')

  # Column 5 interacts controls and fixed effects with congestion
  f <- as.formula(paste('tot_d_elec ~ wind * segmented +',if(j==5) paste0('segmented * (',rhs,')') else rhs))
  m <- lm(f,data=d)

  # Compute month-year clustered standard errors
  X <- model.matrix(m)[,!is.na(coef(m)),drop=FALSE]
  N <- nrow(X); k <- ncol(X); G <- length(unique(d$monthyear))
  S <- rowsum(X * residuals(m),d$monthyear)
  q <- qr(X); B <- matrix(0,k,k); B[q$pivot,q$pivot] <- chol2inv(qr.R(q))
  V <- G/(G-1)*(N-1)/(N-k)*B %*% crossprod(S) %*% B

  # Store coefficients, standard errors and model statistics
  terms <- c('wind','wind:segmented','segmented')
  i <- match(terms,colnames(X))
  results[[j]] <- data.frame(column=j,term=terms,estimate=unname(coef(m)[terms]),se=sqrt(diag(V))[i],N=N,R2=summary(m)$r.squared)
}

# Combine and export regression results
result <- do.call(rbind,results)
print(result)
dir.create('results',showWarnings=FALSE)
write.csv(result,'results/table2.csv',row.names=FALSE)

# Generate the formatted LaTeX table
source("code/export_latex.R")
