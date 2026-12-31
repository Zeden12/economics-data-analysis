# Export the two built-in R datasets to CSV (run once, from the repo root)
data("GrowthDJ", package = "AER")
datasets <- list("python/data/growthdj.csv" = GrowthDJ,
                 "rstudio/data/diamonds.csv" = ggplot2::diamonds)

for (path in names(datasets)) {
  d <- datasets[[path]]
  write.csv(d, path, row.names = FALSE)
  cat("\n", path, ": ", nrow(d), " rows, ", ncol(d), " columns\n", sep = "")
  cat("columns:", names(d), "\n")
  cat("exact duplicate rows:", sum(duplicated(d)), "\n")
  cat("missing values per column:\n")
  print(colSums(is.na(d)))
}
