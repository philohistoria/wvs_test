#!/usr/bin/env python3
"""
Chart: share of WVS-7 respondents who are ACTIVE members of a sport or
recreational organization (Q98), by country.

Q98 = "Active/Inactive membership: Sport or recreational organization"
  0 = Not a member, 1 = Inactive member, 2 = Active member
  negative values = missing/not applicable -> dropped

Output: wvs7_sports_membership_by_country.png
"""
import sys
import datetime
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def ts():
    return datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")

CSV_PATH = "WVS_Cross-National_Wave_7_csv_v6_0.csv"
OUT_PATH = "wvs7_sports_membership_by_country.png"

print(f"[{ts()}] Loading data from {CSV_PATH} ...")
df = pd.read_csv(CSV_PATH, usecols=["Q98", "B_COUNTRY_ALPHA"])
print(f"[{ts()}] Loaded {len(df):,} rows.")

# Drop missing codes (Q98 < 0)
df = df[df["Q98"] >= 0].copy()
print(f"[{ts()}] Rows with valid Q98 (>=0): {len(df):,}")

# Per-country share of ACTIVE members (Q98 == 2)
grp = df.groupby("B_COUNTRY_ALPHA")["Q98"]
share_active = grp.apply(lambda s: (s == 2).mean() * 100.0)
n_per_country = grp.size()

summary = pd.DataFrame({
    "share_active_pct": share_active,
    "n": n_per_country,
}).sort_values("share_active_pct", ascending=True)

n_countries = len(summary)
total_n = int(summary["n"].sum())
print(f"[{ts()}] Countries: {n_countries}, total valid N: {total_n:,}")

top3 = summary.sort_values("share_active_pct", ascending=False).head(3)
bottom3 = summary.sort_values("share_active_pct", ascending=True).head(3)
print(f"[{ts()}] Top 3 countries by active sport-org membership share:")
print(top3[["share_active_pct", "n"]])
print(f"[{ts()}] Bottom 3 countries by active sport-org membership share:")
print(bottom3[["share_active_pct", "n"]])

print(f"[{ts()}] Building plot ...")
fig_height = max(8, n_countries * 0.22)
fig, ax = plt.subplots(figsize=(9, fig_height))

ax.barh(summary.index, summary["share_active_pct"], color="#2b8cbe")
ax.set_xlabel("Active members of a sport or recreational organization (%)")
ax.set_title(
    "WVS Wave 7: Active Membership in Sport/Recreational Organizations by Country\n"
    f"(Q98; N={total_n:,} valid respondents across {n_countries} countries)",
    fontsize=11,
)
ax.set_xlim(0, max(summary["share_active_pct"].max() * 1.1, 5))

for i, (val, n) in enumerate(zip(summary["share_active_pct"], summary["n"])):
    ax.text(val + 0.3, i, f"{val:.1f}%", va="center", fontsize=6)

ax.tick_params(axis="y", labelsize=6.5)
ax.margins(y=0.005)
fig.tight_layout()

fig.savefig(OUT_PATH, dpi=150)
print(f"[{ts()}] Saved plot to {OUT_PATH}")
