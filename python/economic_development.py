"""How do investment, population growth and schooling relate to GDP per capita?"""
from pathlib import Path
import matplotlib
matplotlib.use("Agg")  # save plots to files without opening windows
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import statsmodels.formula.api as smf
from statsmodels.stats.diagnostic import het_breuschpagan, het_white
from statsmodels.stats.outliers_influence import variance_inflation_factor

HERE = Path(__file__).resolve().parent  # paths work from any folder
OUT = HERE / "outputs"
OUT.mkdir(exist_ok=True)
report = open(OUT / "results.txt", "w", encoding="utf-8")

def show(*items):
    """Print to the screen and also save to outputs/results.txt."""
    for item in items:
        print(item)
        print(item, file=report)

# ---- 1. Load and check the data ----
data = pd.read_csv(HERE / "data" / "growthdj.csv")
# Per the AER help page (invest, popgrowth, school are 1960-85 averages, in percent):
#   invest    = investment, including government investment, as a ratio to GDP
#   popgrowth = growth rate of the working-age population
#   school    = fraction of the working-age population enrolled in secondary school
#   gdp85     = GDP per capita in 1985
needed = ["gdp85", "invest", "popgrowth", "school"]
show("1. DATA", f"Rows: {len(data)}, duplicate rows: {data.duplicated().sum()}",
     "Missing values in model variables:", data[needed].isna().sum().to_string())

# ---- 2. Drop rows only if a model variable is missing ----
df = data.dropna(subset=needed).copy()
dropped = data[data[needed].isna().any(axis=1)]
reasons = dropped[needed].isna().apply(lambda r: " + ".join(r.index[r]), axis=1)
show("\n2. SAMPLE", f"Countries kept: {len(df)}, dropped: {len(dropped)}",
     "Dropped countries by what is missing:", reasons.value_counts().to_string(),
     f"Oil producers among those kept: {(df.oil == 'yes').sum()}")

# ---- 3. Describe the data ----
show("\n3. DESCRIPTIVE STATISTICS", df[needed].describe().round(2).to_string(),
     "\nCORRELATIONS", df[needed].corr().round(3).to_string())

# ---- 4. Two models on the same countries ----
rhs = "invest + popgrowth + school"
models = {"level": smf.ols(f"gdp85 ~ {rhs}", df).fit(),
          "log": smf.ols(f"np.log(gdp85) ~ {rhs}", df).fit()}

def check(model):
    """Residual skew and two heteroskedasticity tests (p < 0.05 signals a problem)."""
    bp = het_breuschpagan(model.resid, model.model.exog)[1]
    white = het_white(model.resid, model.model.exog)[1]
    return f"residual skew {model.resid.skew():.2f}, Breusch-Pagan p {bp:.4f}, White p {white:.4f}"

for name, m in models.items():
    show(f"\n4. MODEL: {name} GDP", m.summary(), check(m))

fig, axes = plt.subplots(1, 2, figsize=(11, 4))
for ax, (name, m) in zip(axes, models.items()):
    ax.scatter(m.fittedvalues, m.resid, s=18)
    ax.axhline(0, color="black", linewidth=1)
    ax.set(title=f"{name} GDP model", xlabel="Fitted value", ylabel="Residual")
fig.tight_layout()
fig.savefig(OUT / "residuals_level_vs_log.png", dpi=150)

# ---- 5. Multicollinearity (VIF above about 5 to 10 is a concern) ----
X = models["log"].model.exog
names = models["log"].model.exog_names
show("\n5. VIF", *[f"{n}: {variance_inflation_factor(X, i):.2f}"
                  for i, n in enumerate(names) if n != "Intercept"])

# ---- 6. Preferred model (log GDP), with and without oil producers ----
# Use robust (HC3) errors if either test rejects on the full sample; same choice for both runs
full = models["log"]
robust = min(het_breuschpagan(full.resid, full.model.exog)[1],
             het_white(full.resid, full.model.exog)[1]) < 0.05
errors = "robust HC3" if robust else "ordinary"

for label, sample in [("all countries", df), ("without oil producers", df[df.oil == "no"])]:
    m = smf.ols(f"np.log(gdp85) ~ {rhs}", sample).fit(cov_type="HC3" if robust else "nonrobust")
    table = pd.DataFrame({"coef": m.params, "std_err": m.bse, "p_value": m.pvalues},
                         index=m.model.exog_names).drop("Intercept")
    table["pct_change_in_gdp"] = 100 * (np.exp(table.coef) - 1)  # per 1 unit of x
    show(f"\n6. PREFERRED MODEL, {label}", f"n = {int(m.nobs)}, R-squared = {m.rsquared:.3f}, "
         f"standard errors: {errors}", f"Intercept: {m.params.iloc[0]:.4f}", table.round(4).to_string(), check(m))

# One country has very fast population growth (6.8): leave out only that one
one = smf.ols(f"np.log(gdp85) ~ {rhs}", df[df.popgrowth < 6.8]).fit(cov_type="HC3" if robust else "nonrobust")
show(f"\nWithout only popgrowth 6.8 (n = {int(one.nobs)}): popgrowth coef "
     f"{one.params['popgrowth']:.4f}, p = {one.pvalues['popgrowth']:.4f}")

# ---- 7. Plot: log GDP against each explanatory variable ----
fig, axes = plt.subplots(1, 3, figsize=(13, 4), sharey=True)
for ax, x in zip(axes, ["invest", "popgrowth", "school"]):
    for oil, color in [("no", "tab:blue"), ("yes", "tab:red")]:
        part = df[df.oil == oil]
        ax.scatter(part[x], np.log(part.gdp85), s=18, color=color, label=f"oil: {oil}")
    ax.set_xlabel(x)
axes[0].set_ylabel("log GDP per capita, 1985")
axes[0].legend()
fig.tight_layout()
fig.savefig(OUT / "scatter_log_gdp.png", dpi=150)
report.close()
