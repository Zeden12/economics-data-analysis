# Economics data analysis

Three independent projects for a data analysis final exam, each in a different tool:
Python, R and Gretl.

## Status

| Part | State |
|---|---|
| Setup and datasets for Python and R | Done |
| Python: economic development | Done |
| R: diamond prices | Planned |
| Gretl: Rwanda time series | Planned |
| Exam notes | Planned |

Results are reported only for the Python project, the one that has been run.

## The three projects

### 1. Economic development (Python)

**Question:** how do investment, population growth and schooling relate to GDP per capita?

**Data:** GrowthDJ, one row per country (cross-sectional), 121 countries.

| Column | Meaning |
|---|---|
| `gdp60`, `gdp85` | GDP per capita in 1960 and 1985 |
| `gdpgrowth` | Average growth of GDP per capita, 1960 to 1985 (percent) |
| `popgrowth` | Average growth rate of the working-age population, 1960 to 1985 (percent) |
| `invest` | Average ratio of investment, including government investment, to GDP, 1960 to 1985 (percent) |
| `school` | Average fraction of the working-age population enrolled in secondary school, 1960 to 1985 (percent) |
| `literacy60` | Share of people over 15 who could read and write in 1960 (percent) |
| `oil`, `inter`, `oecd` | Oil producer, better quality data, OECD member (yes/no) |

**Method:** linear regression of GDP per capita in 1985 on `invest`, `popgrowth` and
`school`, first with GDP itself and then with its logarithm, on the same 106 countries.
15 countries are left out because a variable the model needs is missing: 13 have no 1985
GDP (all also lack `popgrowth`), 1 lacks `school`, and 1 lacks `popgrowth` and `school`.

**Why log GDP:** the residuals of the plain GDP model fan out, while those of the log model
are much more even (residual skew 1.47 against 0.43). R-squared was not used to choose,
because the two models have different outcomes. Variance inflation factors are below 1.7.
White's test signals uneven error spread (p = 0.041, Breusch-Pagan p = 0.065), so the log
model uses robust (HC3) standard errors.

**Results** (change in GDP per capita associated with 1 percentage point more of each
variable, holding the other two fixed):

| Variable | All countries (106) | Without oil producers (98) |
|---|---|---|
| `invest` | +4.6% (p < 0.001) | +4.5% (p < 0.001) |
| `school` | +21.0% (p < 0.001) | +20.2% (p < 0.001) |
| `popgrowth` | +3.6% (p = 0.75) | -13.0% (p = 0.033) |
| R-squared | 0.686 | 0.775 |

- Investment and schooling are associated with higher GDP per capita in both samples.
- The population growth result depends on the sample. With all countries there is no clear
  relationship; without oil producers it is negative.
- One oil producer has very fast population growth (6.8) and the highest GDP. Leaving out
  only that country gives a `popgrowth` coefficient of -0.052 (p = 0.51), so it does not
  explain the difference by itself.

These are associations, not causes: one snapshot across countries cannot show what causes
what, and richer countries may also be able to invest and school more.

![Residuals of the two models](python/outputs/residuals_level_vs_log.png)

**Run it** from the repository folder:

```
python -m venv .venv
.venv\Scripts\python.exe -m pip install -r python\requirements.txt
.venv\Scripts\python.exe python\economic_development.py
```

The script is [python/economic_development.py](python/economic_development.py). Its full
output is in [python/outputs/results.txt](python/outputs/results.txt).

### 2. Diamond prices (R)

**Question:** how do carat and cut relate to price?

**Data:** diamonds, one row per diamond (cross-sectional), 53,940 diamonds.

| Column | Meaning |
|---|---|
| `price` | Price in US dollars |
| `carat` | Weight |
| `cut` | Cut quality: Fair, Good, Very Good, Premium, Ideal (worst to best) |
| `color` | Colour, D (best) to J (worst) |
| `clarity` | I1 (worst), SI2, SI1, VS2, VS1, VVS2, VVS1, IF (best) |
| `x`, `y`, `z` | Length, width and depth in mm |
| `depth`, `table` | Depth percentage and relative width of the top |

**Plan:** use all prices, with no upper price limit, and model `log(price)` on
`log(carat)` and cut.

Script: `rstudio/diamond_prices.R` (not written yet).

### 3. Rwanda time series (Gretl)

**Question:** how are GDP growth, inflation and investment related over time?

**Data:** World Bank annual data for Rwanda (not downloaded yet).

**Plan:**

- Keep 1994 and add a dummy variable for that year.
- Compare the results with and without the dummy.
- Check whether the series are stationary and whether the errors are autocorrelated.

Script: `gretl/rwanda_economic_timeseries.inp` (not written yet).

## Data checks

| File | Rows × columns | Missing values | Exact duplicate rows |
|---|---|---|---|
| `python/data/growthdj.csv` | 121 × 10 | yes, see below | 0 |
| `rstudio/data/diamonds.csv` | 53,940 × 10 | none | 146 |

Missing values in GrowthDJ: `gdp60` 5, `gdp85` 13, `gdpgrowth` 4, `popgrowth` 14,
`school` 3, `literacy60` 18. All other columns are complete.

CSV files do not store the order of categories, so a script reading `diamonds.csv`
has to set the order of `cut`, `color` and `clarity` again.

Sources and licences: [docs/data_sources.md](docs/data_sources.md).

## Folders

```
python/    data/  outputs/
rstudio/   data/  outputs/
gretl/     data/  outputs/
docs/      data sources and, later, exam notes
export_data.R   creates the two CSV files
```

## Software

| Tool | Version used |
|---|---|
| Python | 3.14.6 |
| R | 4.6.2 |
| RStudio | 2026.12.1 |
| Gretl | 2026d |

R packages: ggplot2 4.0.5, dplyr 1.2.1, lmtest 0.9.40, sandwich 3.1.3, AER 1.2.17.

## Recreating the data

The two CSV files are already in the repository, so this is only needed to rebuild them.
From the repository folder, with AER and ggplot2 installed:

```
Rscript export_data.R
```

If `Rscript` is not on your PATH, use its full path, for example
`"C:\Program Files\R\R-4.6.2\bin\Rscript.exe" export_data.R`.
