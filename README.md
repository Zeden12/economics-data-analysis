# Economics data analysis

Three independent projects in Python, R and Gretl. Each has its own data and outputs and
runs offline. The results are associations, not causes.

| Project | Question | Data | Main result |
|---|---|---|---|
| Economic development (Python) | How do investment, population growth and schooling relate to GDP per capita? | GrowthDJ, 106 of 121 countries | 1 point more investment goes with 4.6% higher GDP per capita, 1 point more of the working-age population in secondary school with 21%. Population growth is unclear: it depends on whether oil producers are included. |
| Diamond prices (R) | How do carat and cut relate to price? | diamonds, 53,940 stones | 1% more carat goes with 1.7% higher price. At equal carat, an Ideal cut goes with 37% higher price than a Fair cut. |
| Rwanda time series (Gretl) | How are GDP growth, inflation and investment related over time? | World Bank, 1961 to 2025 | No clear association of growth with investment. The inflation result depends on single years, so it is not a firm finding. |

## How to run

Run these from the repository folder. Results and plots are saved in each project's
`outputs/` folder.

**Python** (the first two lines are needed only once, with internet):

```
python -m venv .venv
.venv\Scripts\python.exe -m pip install -r python\requirements.txt
.venv\Scripts\python.exe python\economic_development.py
```

**R** (needs ggplot2, dplyr, lmtest and sandwich):

```
Rscript rstudio/diamond_prices.R
```

In RStudio, set the working directory to the repository folder and click Source.

**Gretl:** first edit the `set workdir` line near the top of the script to the full path of
the `gretl` folder. Then open the script in Gretl and press Ctrl+R, or run:

```
gretlcli -b ./gretl/rwanda_economic_timeseries.inp
```

## Data

Sources, licences and missing values: [docs/data_sources.md](docs/data_sources.md).
