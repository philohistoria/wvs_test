## wvs7_verify_r.R
## R-side verification: shares of religion importance, politics importance,
## and sport activity by country, WVS Wave 7.

cat(sprintf("[%s] Starting script\n", Sys.time()))

suppressMessages(library(data.table))

csv_path <- "/Users/han/Downloads/wvs_test/WVS_Cross-National_Wave_7_csv_v6_0.csv"
out_path <- "/Users/han/Downloads/wvs_test/wvs7_verify_r.csv"

cat(sprintf("[%s] Before loading CSV\n", Sys.time()))
dt <- fread(csv_path, select = c("B_COUNTRY_ALPHA", "Q6", "Q4", "Q98"))
cat(sprintf("[%s] After loading CSV (nrow=%d)\n", Sys.time(), nrow(dt)))

result <- dt[, .(
  share_religion_important = {
    v <- Q6[Q6 >= 0]
    if (length(v) == 0) NA_real_ else round(mean(v %in% c(1, 2)), 6)
  },
  n_religion = sum(Q6 >= 0),
  share_politics_important = {
    v <- Q4[Q4 >= 0]
    if (length(v) == 0) NA_real_ else round(mean(v %in% c(1, 2)), 6)
  },
  n_politics = sum(Q4 >= 0),
  share_sport_active = {
    v <- Q98[Q98 >= 0]
    if (length(v) == 0) NA_real_ else round(mean(v == 2), 6)
  },
  n_sport = sum(Q98 >= 0)
), by = .(country = B_COUNTRY_ALPHA)]

setorder(result, country)

cat(sprintf("[%s] Before writing output CSV\n", Sys.time()))
fwrite(result, out_path)
cat(sprintf("[%s] After writing output CSV\n", Sys.time()))

cat(sprintf("[%s] Number of countries (rows): %d\n", Sys.time(), nrow(result)))
cat(sprintf("[%s] Overall N religion: %d, politics: %d, sport: %d\n",
            Sys.time(), sum(result$n_religion), sum(result$n_politics), sum(result$n_sport)))

cat(sprintf("[%s] Done\n", Sys.time()))
