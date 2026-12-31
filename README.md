# Economics data analysis

Three independent projects for a data analysis final exam, each in a different tool:
Python, R and Gretl.

## Status

| Part | State |
|---|---|
| Setup and datasets for Python and R | Done |
| Python: economic development | Done |
| R: diamond prices | Done |
| Gretl: Rwanda time series | Done |
| Exam notes | Planned |

Results are reported for all three projects. The exam notes are not written yet.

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

**Method:** linear regressions of `log(price)`, using all 53,940 diamonds with every price,
colour and clarity. `cut` is an ordinary factor with Fair as the baseline. Standard errors
are robust (HC3), because the Breusch-Pagan test shows uneven error spread.

1. `log(carat)`
2. `log(carat)` and cut
3. `log(carat)`, cut, colour and clarity, as a check

| | Model 1 | Model 2 | Model 3 |
|---|---|---|---|
| Price with 1% more carat | +1.68% | +1.70% | +1.88% |
| R-squared | 0.933 | 0.937 | 0.983 |

Price compared with a Fair cut of the same carat:

| Cut | Model 2 | Model 3 |
|---|---|---|
| Good | +17.7% | +8.3% |
| Very Good | +27.2% | +12.4% |
| Premium | +26.9% | +15.0% |
| Ideal | +37.3% | +17.5% |

- Carat has by far the strongest association with price.
- Better cuts are associated with higher prices once carat is held fixed. Ideal stones have
  the lowest median price (1,810 US dollars) because they are small (median 0.54 carat).
- The cut differences roughly halve when colour and clarity are added.
- With this many rows almost everything is statistically significant, so the size of each
  effect matters more. These are associations, not causes.

**Data decisions:** the 146 exact duplicate rows are kept, since there is no ID column and
they may be different stones. Removing them changes no Model 2 coefficient by more than
0.0015. Some rows have impossible sizes (20 with a 0 mm length, width or depth, 3 with a
width or depth above 30 mm); they are kept because the models do not use `x`, `y` or `z`.
An earlier $10,000 price limit and a G / VS1 / VS2 filter are not used: the first removes
5,222 diamonds based on the outcome itself, the second keeps only 4,495 diamonds.

**Limits:** prices stop at 18,823 US dollars, so the fitted line overshoots for very large
stones. There are also no prices between 1,454 and 1,546 dollars.

![log(price) against log(carat)](rstudio/outputs/2_log_price_log_carat.png)

**Run it** from the repository folder, with ggplot2, dplyr, lmtest and sandwich installed:

```
Rscript rstudio/diamond_prices.R
```

In RStudio, set the working directory to the repository folder and click Source. The script
is [rstudio/diamond_prices.R](rstudio/diamond_prices.R). Its full output is in
[rstudio/outputs/results.txt](rstudio/outputs/results.txt).

### 3. Rwanda time series (Gretl)

**Question:** how are GDP growth, inflation and investment related over time?

**Data:** World Bank annual data for Rwanda, 1960 to 2025, downloaded on 2026-12-31
(CC BY 4.0).

| Column | Meaning |
|---|---|
| `gdp_growth` | Real GDP growth (annual percent) |
| `deflator_inflation` | Inflation measured by the GDP deflator (annual percent), the main measure |
| `inflation` | Consumer price inflation (annual percent), used as a check |
| `investment` | Gross capital formation (percent of GDP) |

Consumer inflation is missing for 1960 to 1966, 1994 and 1995, so it cannot be used with a
1994 dummy. The GDP deflator covers 1961 to 2025 without gaps. It measures the prices of
everything produced, not what consumers pay (correlation with consumer inflation 0.56 over
57 shared years). No missing value is filled in.

**Investment jumps:** investment falls from 42.5% of GDP in 2005 to 15.2% in 2006 and rises
from 18.2% in 2020 to 36.1% in 2021. This looks like a change in measurement, but no note
explaining it was found, so **the cause is not confirmed**. The data is unchanged.

**Main model:** `gdp_growth` on `deflator_inflation`, `investment`, a 1994 dummy and a
2006 to 2020 dummy, 1961 to 2025 (65 years).

**Unit root tests (ADF):** growth, deflator inflation and the change in investment are
stationary. Investment in levels is not shown to be (p = 0.17). Sudden jumps can make a
series look non-stationary, so the yearly change in investment is also used as a check.

**Error tests:** Breusch-Godfrey finds no autocorrelation (p = 0.195 for order 1, 0.435 for
order 2). Both heteroskedasticity tests reject (Breusch-Pagan p < 0.001, White p = 0.045),
so HAC standard errors are used. The HAC error of a single-year dummy is unreliably small,
so its t-ratio should not be quoted.

| Main model | Coefficient | p-value |
|---|---|---|
| `deflator_inflation` | -0.004 | 0.976 |
| `investment` | 0.064 | 0.638 |
| 1994 dummy | -55.26 | < 0.001 |
| 2006 to 2020 dummy | 2.27 | 0.343 |

**Checks** (b = coefficient):

| Model | n | b inflation | p | b investment | p | R-squared |
|---|---|---|---|---|---|---|
| Main model | 65 | -0.004 | 0.976 | 0.064 | 0.638 | 0.517 |
| No 2006 to 2020 dummy | 65 | -0.010 | 0.933 | 0.004 | 0.965 | 0.512 |
| No 1994 dummy | 65 | -0.033 | 0.752 | 0.161 | 0.304 | 0.031 |
| No dummies | 65 | -0.048 | 0.626 | 0.040 | 0.685 | 0.006 |
| Add 1995 dummy | 65 | -0.125 | 0.002 | 0.037 | 0.783 | 0.691 |
| Add 1995 and 1975 dummies | 65 | -0.180 | 0.123 | 0.027 | 0.835 | 0.695 |
| Change in investment, without 2006 and 2021 | 63 | -0.010 | 0.931 | 0.041 | 0.797 | 0.515 |
| Consumer inflation, 1996 to 2025 | 30 | 0.033 | 0.759 | 0.140 | 0.458 | 0.123 |

**What this says**

- Investment shows no clear association with growth in any version.
- The inflation result depends on single years, so **it is not a firm finding**. It is near
  zero in the main model, -0.125 (p = 0.002) with a 1995 dummy, and -0.180 (p = 0.123) once
  1975, when deflator inflation was 88%, also has a dummy.
- 1994 dominates the fit: R-squared falls from 0.52 to 0.03 without its dummy.
- These are associations, not causes.

**Limit:** real growth is calculated using the deflator, so errors in the deflator can
create a negative link between growth and deflator inflation.

![Investment over time](gretl/outputs/investment.png)

**Run it:** first edit the `set workdir` line near the top of the script if the repository
is not in `D:/economics-data-analysis`. In the Gretl window, open the script and press
Ctrl+R. From the command line, in the repository folder:

```
gretlcli -b ./gretl/rwanda_economic_timeseries.inp
```

If `gretlcli` is not on your PATH, use its full path, for example
`"C:\Program Files\gretl\gretlcli.exe"`. The script is
[gretl/rwanda_economic_timeseries.inp](gretl/rwanda_economic_timeseries.inp). Its full
output is in [gretl/outputs/results.txt](gretl/outputs/results.txt).

## Data checks

| File | Rows × columns | Missing values | Exact duplicate rows |
|---|---|---|---|
| `python/data/growthdj.csv` | 121 × 10 | yes, see below | 0 |
| `rstudio/data/diamonds.csv` | 53,940 × 10 | none | 146 |
| `gretl/data/rwanda_wb.csv` | 66 × 5 | yes, see the Gretl section | 0 |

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
export_data.R   creates the Python and R CSV files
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

All data files are already in the repository. The Python and R ones can be rebuilt.
From the repository folder, with AER and ggplot2 installed:

```
Rscript export_data.R
```

If `Rscript` is not on your PATH, use its full path, for example
`"C:\Program Files\R\R-4.6.2\bin\Rscript.exe" export_data.R`.
