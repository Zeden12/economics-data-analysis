# Data sources and licences

Both CSV files were created by `export_data.R` (R 4.6.2). Checked on 2026-12-31.

## GrowthDJ (`python/data/growthdj.csv`)

- 121 countries, 10 variables, cross-sectional. Column names are AER's own.
- From the R package AER 1.2.17, licensed GPL-2 | GPL-3.
- Original source per the AER help page: Journal of Applied Econometrics Data Archive
  (Durlauf & Johnson, 1995). The figures come from Penn World Table 4.0 as given in
  Mankiw, Romer & Weil (1992); `literacy60` is from the World Bank.
- **Not confirmed:** we could not read the archive's own reuse terms, so only the
  package licence is established. Cite the sources above.
- Missing values: gdp60 5, gdp85 13, gdpgrowth 4, popgrowth 14, school 3, literacy60 18.
- Exact duplicate rows: 0.

## diamonds (`rstudio/data/diamonds.csv`)

- 53,940 diamonds, 10 variables, cross-sectional.
- From the R package ggplot2 4.0.5, licensed MIT + file LICENSE.
- Missing values: none. Exact duplicate rows: 146.
- CSV does not store the order of `cut`, `color` and `clarity`, so a script that reads
  this file must set it again.

## Rwanda World Bank data (`gretl/data/rwanda_wb.csv`)

- Annual, 1960 to 2025, one row per year. Downloaded on 2026-12-31 from the World Bank API
  (World Development Indicators, last updated 2026-12-16):
  `https://api.worldbank.org/v2/country/RWA/indicator/<code>`
- Licence: CC BY 4.0 (https://datacatalog.worldbank.org/public-licenses#cc-by).

| Column | Code | Indicator | Original source | Missing years |
|---|---|---|---|---|
| `gdp_growth` | NY.GDP.MKTP.KD.ZG | GDP growth (annual %) | National statistics, OECD, World Bank staff | 1960 |
| `deflator_inflation` | NY.GDP.DEFL.KD.ZG | Inflation, GDP deflator (annual %) | National accounts | 1960 |
| `inflation` | FP.CPI.TOTL.ZG | Inflation, consumer prices (annual %) | IMF International Financial Statistics | 1960-1966, 1994, 1995 |
| `investment` | NE.GDI.TOTL.ZS | Gross capital formation (% of GDP) | National statistics, OECD, World Bank staff | none |

Missing values are left empty. None are filled in.
