#  this is some edits by Han Zhang
## hi??
# fail
# WVS Wave 7: country-level average of Q4 (importance of politics in life).
# Q4 scale: 1 = very important ... 4 = not at all important; negative codes = missing.

library(data.table)
library(ggplot2)

dt <- fread("WVS_Cross-National_Wave_7_csv_v6_0.csv",
            select = c("B_COUNTRY_ALPHA", "Q4"))
dt <- dt[Q4 > 0]

means <- dt[, .(mean_q4 = mean(Q4), n = .N), by = B_COUNTRY_ALPHA]

iso3_names <- c(
  AND = "Andorra", ARG = "Argentina", ARM = "Armenia", AUS = "Australia",
  BGD = "Bangladesh", BOL = "Bolivia", BRA = "Brazil", CAN = "Canada",
  CHL = "Chile", CHN = "China", COL = "Colombia", CYP = "Cyprus",
  CZE = "Czechia", DEU = "Germany", ECU = "Ecuador", EGY = "Egypt",
  ETH = "Ethiopia", GBR = "United Kingdom", GRC = "Greece",
  GTM = "Guatemala", HKG = "Hong Kong SAR", IDN = "Indonesia",
  IND = "India", IRN = "Iran", IRQ = "Iraq", JOR = "Jordan",
  JPN = "Japan", KAZ = "Kazakhstan", KEN = "Kenya", KGZ = "Kyrgyzstan",
  KOR = "South Korea", LBN = "Lebanon", LBY = "Libya", MAC = "Macao SAR",
  MAR = "Morocco", MDV = "Maldives", MEX = "Mexico", MMR = "Myanmar",
  MNG = "Mongolia", MYS = "Malaysia", NGA = "Nigeria", NIC = "Nicaragua",
  NIR = "Northern Ireland", NLD = "Netherlands", NZL = "New Zealand",
  PAK = "Pakistan", PER = "Peru", PHL = "Philippines", PRI = "Puerto Rico",
  ROU = "Romania", RUS = "Russia", SGP = "Singapore", SRB = "Serbia",
  SVK = "Slovakia", THA = "Thailand", TJK = "Tajikistan", TUN = "Tunisia",
  TUR = "Turkey", TWN = "Taiwan ROC", UKR = "Ukraine", URY = "Uruguay",
  USA = "United States", UZB = "Uzbekistan", VEN = "Venezuela",
  VNM = "Vietnam", ZWE = "Zimbabwe"
)
means[, country := ifelse(B_COUNTRY_ALPHA %in% names(iso3_names),
                          iso3_names[B_COUNTRY_ALPHA], B_COUNTRY_ALPHA)]

# Most-important (lowest mean) at the top of the chart
means <- means[order(-mean_q4)]
means[, country := factor(country, levels = country)]

p <- ggplot(means, aes(x = mean_q4, y = country)) +
  geom_col(fill = "#2a78d6", width = 0.72) +
  geom_text(aes(label = sprintf("%.2f", mean_q4)),
            hjust = -0.25, size = 2.4, color = "#555555") +
  scale_x_continuous(limits = c(0, 4), breaks = 1:4,
                     expand = expansion(mult = c(0, 0.02))) +
  labs(
    title = "How important is politics in your life?",
    subtitle = "Country means, World Values Survey Wave 7 (lower bar = more important)",
    x = "Mean of Q4: importance of politics in life\n(1 = very important, 4 = not at all important)",
    y = NULL
  ) +
  theme_minimal(base_size = 9) +
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_line(color = "#e6e6e6", linewidth = 0.4),
    axis.text.y = element_text(size = 6.5, color = "#333333"),
    axis.text.x = element_text(color = "#666666"),
    plot.title = element_text(face = "bold", size = 11, color = "#222222"),
    plot.subtitle = element_text(size = 9, color = "#444444"),
    plot.title.position = "plot"
  )

ggsave("wvs7_politics_importance_by_country_ggplot.png", p,
       width = 8, height = 0.22 * nrow(means) + 2, dpi = 200, bg = "white")

cat(nrow(means), "countries, N respondents used =", sum(means$n), "\n")
print(means[order(mean_q4)][c(1:3, (.N - 2):.N), .(country, mean_q4, n)])
