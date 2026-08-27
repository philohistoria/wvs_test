## wvs7_compare.R
## Compare R and Python verification outputs.

cat(sprintf("[%s] Starting comparison\n", Sys.time()))

suppressMessages(library(data.table))

r_path <- "/Users/han/Downloads/wvs_test/wvs7_verify_r.csv"
py_path <- "/Users/han/Downloads/wvs_test/wvs7_verify_python.csv"

r_dt <- fread(r_path)
py_dt <- fread(py_path)

cat(sprintf("[%s] R rows: %d, Python rows: %d\n", Sys.time(), nrow(r_dt), nrow(py_dt)))

stopifnot(nrow(r_dt) == 66)
stopifnot(nrow(py_dt) == 66)

r_countries <- sort(r_dt$country)
py_countries <- sort(py_dt$country)

if (!identical(r_countries, py_countries)) {
  cat("Country sets differ!\n")
  cat("In R not Python:", setdiff(r_countries, py_countries), "\n")
  cat("In Python not R:", setdiff(py_countries, r_countries), "\n")
  stop("Country set mismatch")
} else {
  cat(sprintf("[%s] Country sets identical (66 countries)\n", Sys.time()))
}

setkey(r_dt, country)
setkey(py_dt, country)

merged <- merge(r_dt, py_dt, by = "country", suffixes = c("_r", "_py"))

tol <- 1e-6

share_cols <- c("share_religion_important", "share_politics_important", "share_sport_active")
n_cols <- c("n_religion", "n_politics", "n_sport")

discrepancies <- data.frame(country = character(), column = character(),
                             r_value = character(), py_value = character(),
                             stringsAsFactors = FALSE)

for (col in share_cols) {
  rc <- merged[[paste0(col, "_r")]]
  pc <- merged[[paste0(col, "_py")]]
  diff <- abs(rc - pc) > tol
  diff[is.na(diff)] <- TRUE
  if (any(diff)) {
    bad <- merged$country[diff]
    for (ctry in bad) {
      discrepancies <- rbind(discrepancies, data.frame(
        country = ctry, column = col,
        r_value = as.character(merged[[paste0(col, "_r")]][merged$country == ctry]),
        py_value = as.character(merged[[paste0(col, "_py")]][merged$country == ctry])
      ))
    }
  }
}

for (col in n_cols) {
  rc <- merged[[paste0(col, "_r")]]
  pc <- merged[[paste0(col, "_py")]]
  diff <- rc != pc
  diff[is.na(diff)] <- TRUE
  if (any(diff)) {
    bad <- merged$country[diff]
    for (ctry in bad) {
      discrepancies <- rbind(discrepancies, data.frame(
        country = ctry, column = col,
        r_value = as.character(merged[[paste0(col, "_r")]][merged$country == ctry]),
        py_value = as.character(merged[[paste0(col, "_py")]][merged$country == ctry])
      ))
    }
  }
}

n_matching_rows <- length(unique(merged$country)) - length(unique(discrepancies$country))

cat(sprintf("[%s] Rows fully matching: %d out of %d\n", Sys.time(), n_matching_rows, nrow(merged)))

if (nrow(discrepancies) > 0) {
  cat("Discrepancies found:\n")
  print(discrepancies)
  verdict <- "FAIL"
} else {
  cat("No discrepancies found.\n")
  verdict <- "PASS"
}

cat(sprintf("[%s] VERDICT: %s\n", Sys.time(), verdict))
cat(sprintf("[%s] Done\n", Sys.time()))
