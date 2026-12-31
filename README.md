# Economics data analysis

Three independent projects for a data analysis final exam, each in a different tool:
Python, R and Gretl.

## Status

| Part | State |
|---|---|
| Setup and datasets for Python and R | Done |
| Python: economic development | Planned |
| R: diamond prices | Planned |
| Gretl: Rwanda time series | Planned |
| Exam notes | Planned |

No models have been estimated yet, so this page reports no results.

## The three projects

### 1. Economic development (Python)

**Question:** how do investment, population growth and schooling relate to GDP per capita?

**Data:** GrowthDJ, one row per country (cross-sectional), 121 countries.

| Column | Meaning |
|---|---|
| `gdp60`, `gdp85` | GDP per capita in 1960 and 1985 |
| `gdpgrowth` | Average growth of GDP per capita, 1960 to 1985 (percent) |
| `popgrowth` | Average growth of the working-age population, 1960 to 1985 (percent) |
| `invest` | Average investment as a share of GDP, 1960 to 1985 (percent) |
| `school` | Average share of the working-age population in secondary school, 1960 to 1985 (percent) |
| `literacy60` | Share of people over 15 who could read and write in 1960 (percent) |
| `oil`, `inter`, `oecd` | Oil producer, better quality data, OECD member (yes/no) |

**Plan:** check whether the logarithm of GDP per capita fits better than GDP per capita
itself. Results will be described as associations, not causes, because one snapshot
across countries cannot show what causes what.

Script: `python/economic_development.py` (not written yet).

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

## Data checks so far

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
