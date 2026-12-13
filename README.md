# ARE 202A — Replication Assignment

Marin Perrault | University of California, Davis | December 2026

## Paper and replication objective

Fell, Harrison, Daniel T. Kaffine, and Kevin Novan (2021). “Emissions, Transmission, and the Environmental Value of Renewable Energy.” *American Economic Journal: Economic Policy*, 13(2), 241–272. https://doi.org/10.1257/pol.20190258.

This repository reproduces the main coefficients in Table 2, Panel A (ERCOT), columns (1)–(5), using R instead of Stata. These five OLS specifications examine how the marginal environmental value of wind generation differs between congested and uncongested electricity markets. The instrumental-variable specification in column (6) is outside the scope of this replication.

## Repository structure

```text
.
├── README.md             # Replication instructions
├── report.pdf            # Replication report
├── code/
│   ├── run.R             # Estimate the five OLS specifications
│   ├── export_latex.R    # Export the regression table to LaTeX
│   └── extract.py        # Optional data extraction script
├── data/
│   └── ercot.csv         # Analysis dataset
└── results/              # Generated output tables
    ├── table2.csv
    └── table2.tex
```

## Data

The data come from the authors' original [replication package](https://www.openicpsr.org/openicpsr/project/119513/version/V1/view), specifically `ERCOT_Final.dta`. The included CSV retains all 43,824 hourly observations and the 17 variables required for the five specifications. No observations are intentionally excluded and no additional sample restrictions are imposed.

### Data source and license

Fell, Harrison, Daniel Kaffine, and Kevin Novan (2021). *Data and Code for: Emissions, Transmission, and the Environmental Value of Renewable Energy*. American Economic Association, distributed by ICPSR. https://doi.org/10.3886/E119513V1.

The original replication package is licensed under the [Creative Commons Attribution 4.0 International License (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). The original ERCOT dataset was reduced to the variables required for this replication and converted from Stata format to CSV. The resulting dataset, `data/ercot.csv`, is redistributed under the same license.

### Data extraction

The extraction procedure is documented in `code/extract.py`. This replication starts from the authors' final analysis dataset rather than reconstructing it from raw sources. The original Stata file and replication package are not required to run the main analysis.

For provenance only, the CSV can be regenerated from the original Stata file using Python with pandas installed. From the repository root, run:

```bash
python code/extract.py /path/to/ERCOT_Final.dta
```

## Software requirements

- R (base R only; no additional packages required).
- Python and pandas are needed only for the optional data extraction step.
- LaTeX with the `booktabs` package is needed only to typeset the exported table in a document.

## Reproduction instructions

1. Download or clone this repository and extract it if downloaded as a ZIP file.
2. Open R or RStudio and set the working directory to the repository root (the folder containing `README.md`).
3. Run:

```r
source("code/run.R")
```

Alternatively, from a terminal opened in the repository root:

```bash
Rscript code/run.R
```

No additional data downloads or Stata installation are required.

## Empirical specifications

All five models use total hourly environmental damages as the dependent variable and include wind generation, a congestion indicator, their interaction, and hour-by-month, month-by-year, and day-of-week fixed effects. Standard errors are clustered by month-year.

| Controls | (1) | (2) | (3) | (4) | (5) |
|---|---|---|---|---|---|
| Additional controls | N | N | Y | Y | Y |
| Zonal load | N | N | N | Y | Y |
| Fully interacted | N | N | N | N | Y |
| IV | N | N | N | N | N |

Column (2) adds linear and quadratic total load and fuel-price-ratio controls. Column (3) adds temperature, SPP wind generation and SPP load controls. Column (4) replaces total load with zonal loads. Column (5) interacts the controls and fixed effects with congestion. Continuous controls are rescaled for numerical stability before estimation.

## Outputs

- `results/table2.csv`: estimated coefficients, clustered standard errors, observation counts and R-squared values.
- `results/table2.tex`: formatted LaTeX table reporting the three main coefficients and specification indicators.

The table can be included in a LaTeX document using `\input{results/table2.tex}`. The comparison with the published estimates and the proposed extension are discussed in the accompanying assignment report.
