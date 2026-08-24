"""WVS Wave 7: country-level average of Q4 (importance of politics in life).

Q4 scale: 1 = very important ... 4 = not at all important; negative codes = missing.
"""
import pandas as pd
import matplotlib.pyplot as plt

CSV = "WVS_Cross-National_Wave_7_csv_v6_0.csv"

df = pd.read_csv(CSV, usecols=["B_COUNTRY_ALPHA", "Q4"])
df = df[df["Q4"] > 0]

means = df.groupby("B_COUNTRY_ALPHA")["Q4"].mean().sort_values()

iso3_names = {
    "AND": "Andorra", "ARG": "Argentina", "ARM": "Armenia", "AUS": "Australia",
    "BGD": "Bangladesh", "BOL": "Bolivia", "BRA": "Brazil", "CAN": "Canada",
    "CHL": "Chile", "CHN": "China", "COL": "Colombia", "CYP": "Cyprus",
    "CZE": "Czechia", "DEU": "Germany", "ECU": "Ecuador", "EGY": "Egypt",
    "ETH": "Ethiopia", "GBR": "United Kingdom", "GRC": "Greece",
    "GTM": "Guatemala", "HKG": "Hong Kong SAR", "IDN": "Indonesia",
    "IND": "India", "IRN": "Iran", "IRQ": "Iraq", "JOR": "Jordan",
    "JPN": "Japan", "KAZ": "Kazakhstan", "KEN": "Kenya", "KGZ": "Kyrgyzstan",
    "KOR": "South Korea", "LBN": "Lebanon", "LBY": "Libya", "MAR": "Morocco",
    "MDV": "Maldives", "MEX": "Mexico", "MMR": "Myanmar", "MNG": "Mongolia",
    "MYS": "Malaysia", "NGA": "Nigeria", "NIC": "Nicaragua",
    "NLD": "Netherlands", "NZL": "New Zealand", "PAK": "Pakistan",
    "PER": "Peru", "PHL": "Philippines", "PRI": "Puerto Rico",
    "ROU": "Romania", "RUS": "Russia", "SGP": "Singapore", "SRB": "Serbia",
    "SVK": "Slovakia", "THA": "Thailand", "TJK": "Tajikistan",
    "TUN": "Tunisia", "TUR": "Turkey", "TWN": "Taiwan ROC",
    "UKR": "Ukraine", "URY": "Uruguay", "USA": "United States",
    "UZB": "Uzbekistan", "VEN": "Venezuela", "VNM": "Vietnam",
    "ZWE": "Zimbabwe", "MAC": "Macao SAR", "NIR": "Northern Ireland",
}
labels = [iso3_names.get(c, c) for c in means.index]

fig, ax = plt.subplots(figsize=(9, 0.28 * len(means) + 1.6), dpi=200)
fig.patch.set_facecolor("white")
ax.set_facecolor("white")

bars = ax.barh(range(len(means)), means.values, height=0.72,
               color="#2a78d6", zorder=3)
ax.set_yticks(range(len(means)))
ax.set_yticklabels(labels, fontsize=8, color="#333333")
ax.invert_yaxis()  # smallest mean (politics most important) at top

for i, v in enumerate(means.values):
    ax.text(v + 0.02, i, f"{v:.2f}", va="center", fontsize=7, color="#555555")

ax.set_xlim(0, 4)
ax.set_xticks([1, 2, 3, 4])
ax.set_xlabel("Mean of Q4: importance of politics in life\n"
              "(1 = very important, 4 = not at all important)",
              fontsize=9, color="#333333")
ax.set_title("How important is politics in your life?\n"
             "Country means, World Values Survey Wave 7 (lower bar = more important)",
             fontsize=11, color="#222222", loc="left", pad=12)

ax.spines[["top", "right", "left"]].set_visible(False)
ax.spines["bottom"].set_color("#cccccc")
ax.tick_params(axis="x", colors="#666666", labelsize=8)
ax.tick_params(axis="y", length=0)
ax.grid(axis="x", color="#e6e6e6", linewidth=0.8, zorder=0)

fig.tight_layout()
fig.savefig("wvs7_politics_importance_by_country.png", bbox_inches="tight")
print(f"{len(means)} countries, N respondents used = {len(df)}")
print(means.head(5))
print(means.tail(5))
