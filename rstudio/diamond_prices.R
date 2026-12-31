# How do carat and cut relate to diamond price?
# Run from the repo folder: Rscript rstudio/diamond_prices.R   (or Source it in RStudio)
library(ggplot2)
library(dplyr)
library(lmtest)
library(sandwich)

# ---- 1. Paths and data ----
base <- if (dir.exists("rstudio")) "rstudio" else "."   # repo folder or rstudio folder
if (!file.exists(file.path(base, "data", "diamonds.csv"))) stop("Set the working directory to the repo folder")
out <- file.path(base, "outputs")
dir.create(out, showWarnings = FALSE)
options(width = 100)
sink(file.path(out, "results.txt"), split = TRUE)        # show output and save it
d <- read.csv(file.path(base, "data", "diamonds.csv"))

# ---- 2. Data checks ----
cat("2. DATA CHECKS\nRows:", nrow(d), " Columns:", ncol(d), "\n")
print(sapply(d, class))
cat("\nMissing values in the whole table:", sum(is.na(d)), "\n")
cat("Exact duplicate rows:", sum(duplicated(d)), "\n")
cat("Price or carat of zero or less:", sum(d$price <= 0 | d$carat <= 0), "\n")
cat("Rows with a length, width or depth (x, y, z) of 0 mm:", sum(d$x == 0 | d$y == 0 | d$z == 0), "\n")
cat("Rows with y or z above 30 mm (implausible):", sum(d$y > 30 | d$z > 30), "\n")
# All rows are kept: there is no ID column, so identical rows may be different stones,
# and the models do not use x, y or z. Section 7 checks the duplicate decision.

# ---- 3. Categories: ordinary (not ordered) factors, first level is the baseline ----
d$cut <- factor(d$cut, levels = c("Fair", "Good", "Very Good", "Premium", "Ideal"))
d$color <- factor(d$color, levels = c("D", "E", "F", "G", "H", "I", "J"))
d$clarity <- factor(d$clarity, levels = c("I1", "SI2", "SI1", "VS2", "VS1", "VVS2", "VVS1", "IF"))
stopifnot(!anyNA(d[c("cut", "color", "clarity")]))

# ---- 4. Descriptive statistics ----
cat("\n4. DESCRIPTIVE STATISTICS\n")
print(summary(d[c("price", "carat", "depth", "table", "x", "y", "z")]))
cat("\nBy cut:\n")
print(as.data.frame(d %>% group_by(cut) %>%
  summarise(count = n(), median_price = median(price), median_carat = median(carat))))

# ---- 5. Models (same rows and same outcome, so R-squared can be compared) ----
m1 <- lm(log(price) ~ log(carat), data = d)
m2 <- lm(log(price) ~ log(carat) + cut, data = d)
m3 <- lm(log(price) ~ log(carat) + cut + color + clarity, data = d)
models <- list("Model 1: carat" = m1, "Model 2: carat + cut" = m2,
               "Model 3: carat + cut + color + clarity" = m3)
for (name in names(models)) {
  m <- models[[name]]
  cat("\n5.", name, "(robust HC3 standard errors)\n")
  print(coeftest(m, vcov = vcovHC(m, type = "HC3")))
  cat("R-squared:", round(summary(m)$r.squared, 4),
      " Breusch-Pagan p:", format.pval(bptest(m)$p.value, digits = 3), "\n")
}

# ---- 6. Effect sizes ----
cat("\n6. EFFECT SIZES\n")
for (name in names(models)) {
  b <- coef(models[[name]])["log(carat)"]
  cat(name, ": 1% more carat goes with", round(b, 2), "% higher price; double the carat with",
      round(100 * (2^b - 1)), "% higher\n")
}
cat("\nPrice difference from a Fair cut, in percent: 100*(exp(b)-1)\n")
cuts <- paste0("cut", levels(d$cut)[-1])
print(data.frame(cut = levels(d$cut)[-1],
                 model2 = round(100 * (exp(coef(m2)[cuts]) - 1), 1),
                 model3 = round(100 * (exp(coef(m3)[cuts]) - 1), 1)), row.names = FALSE)

# ---- 7. Check: Model 2 without the duplicate rows ----
m2u <- update(m2, data = d[!duplicated(d), ])
cat("\n7. Largest change in any Model 2 coefficient without duplicates:",
    signif(max(abs(coef(m2) - coef(m2u))), 2), "\n")

# ---- 8. Plots ----
blue <- "#0072B2"; orange <- "#D55E00"                   # same two colours in every project
theme_set(theme_minimal(base_size = 15))                 # one clean style, larger text
save_plot <- function(p, file) {
  if (interactive()) print(p)                            # also show in RStudio
  ggsave(file.path(out, file), p, width = 8, height = 5, dpi = 300, bg = "white")
}
save_plot(ggplot(d, aes(price)) + geom_histogram(binwidth = 500, boundary = 0, fill = blue) +
  labs(title = "Half of diamonds cost $2,401 or less", x = "Price (US$)",
       y = "Number of diamonds"), "1_price_distribution.png")
save_plot(ggplot(d, aes(log(carat), log(price))) + geom_point(alpha = 0.05, colour = blue) +
  geom_smooth(method = "lm", formula = y ~ x, colour = orange) +
  labs(title = "Heavier diamonds cost more", x = "Log of weight (carat)",
       y = "Log of price (US$)"), "2_log_price_log_carat.png")
save_plot(ggplot(d, aes(cut, price)) + geom_boxplot(fill = blue, alpha = 0.35) + scale_y_log10() +
  labs(title = "Ideal cut has the lowest median price", x = "Cut quality",
       y = "Price (US$, log scale)"), "3_price_by_cut.png")
res <- data.frame(fitted = fitted(m2), residual = resid(m2))
save_plot(ggplot(res, aes(fitted, residual)) + geom_point(alpha = 0.05, colour = blue) +
  geom_hline(yintercept = 0, colour = orange, linewidth = 1) +
  labs(title = "Model 2 errors are unevenly spread", x = "Fitted log price (US$)",
       y = "Residual (log points)"), "4_residuals_model2.png")

# ---- 9. Main results ----
ct <- coeftest(m2, vcov = vcovHC(m2, type = "HC3"))
k <- grep("^cut", rownames(ct))                          # rows of the cut coefficients
pct <- sprintf("%+.1f%%", 100 * (exp(ct[k, 1]) - 1))
clear <- all(ct[c(which(rownames(ct) == "log(carat)"), k), 4] < 0.05)
p_text <- function(p) if (p < 0.001) "p < 0.001" else paste("p =", round(p, 4))
cat("\n9. MAIN RESULTS (Model 2: log price on log carat and cut)\n")
cat("Diamonds used:", nobs(m2), "   R-squared:", round(summary(m2)$r.squared, 3), "\n")
cat("1% more carat:", paste0(round(ct["log(carat)", 1], 2), "%"), "higher price,", p_text(ct["log(carat)", 4]), "\n")
cat("Cut against", levels(d$cut)[1], ":", paste(sub("cut", "", rownames(ct)[k]), pct, collapse = ", "), "\n")
cat("Largest p-value among the cuts:", p_text(max(ct[k, 4])), "\n")
cat("Conclusion:", if (clear) "carat and cut are both clearly associated with price." else
    "not every carat or cut effect is clear.", "\n")
sink()
