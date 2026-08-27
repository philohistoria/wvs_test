#!/usr/bin/env python3
"""
Chart: share of respondents saying politics is "very important" or "rather
important" in life (WVS Wave 7, Q4), by country.

Q4: "Important in life: Politics" (1=Very important ... 4=Not at all
important; negative values are missing/not answered).

Output: wvs7_politics_importance_by_country_new.png
"""
import datetime as dt

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

CSV_PATH = "WVS_Cross-National_Wave_7_csv_v6_0.csv"
OUT_PNG = "wvs7_politics_importance_by_country_new.png"


def ts():
    return dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def main():
    print(f"[{ts()}] Loading data from {CSV_PATH} ...")
    df = pd.read_csv(
        CSV_PATH,
        usecols=["B_COUNTRY_ALPHA", "B_COUNTRY", "Q4"],
        low_memory=False,
    )
    print(f"[{ts()}] Loaded {len(df):,} rows.")

    country_col = "B_COUNTRY_ALPHA" if "B_COUNTRY_ALPHA" in df.columns else "B_COUNTRY"

    # Drop missing/negative Q4 codes
    valid = df[df["Q4"] >= 0].copy()
    n_dropped = len(df) - len(valid)
    print(
        f"[{ts()}] Dropped {n_dropped:,} rows with missing/negative Q4; "
        f"{len(valid):,} valid rows remain."
    )

    valid["important"] = valid["Q4"].isin([1, 2])

    grouped = (
        valid.groupby(country_col)
        .agg(share_important=("important", "mean"), n=("important", "size"))
        .reset_index()
    )
    grouped["pct_important"] = grouped["share_important"] * 100
    grouped = grouped.sort_values("pct_important", ascending=True)

    n_countries = len(grouped)
    total_n = int(grouped["n"].sum())
    print(f"[{ts()}] Computed shares for {n_countries} countries; total N={total_n:,}.")

    print(f"[{ts()}] Building plot ...")
    fig_height = max(8, 0.28 * n_countries)
    fig, ax = plt.subplots(figsize=(10, fig_height))

    ax.barh(grouped[country_col], grouped["pct_important"], color="#3B6FA0")
    ax.set_xlabel("Share saying politics is 'very' or 'rather' important (%)")
    ax.set_ylabel("Country")
    ax.set_title(
        "Importance of Politics in Life, by Country\n"
        "WVS Wave 7 (Q4: 'very important' or 'rather important')"
    )
    ax.set_xlim(0, 100)
    ax.tick_params(axis="y", labelsize=7)
    ax.grid(axis="x", linestyle="--", alpha=0.4)

    ax.text(
        0.99,
        0.01,
        f"N = {total_n:,} respondents across {n_countries} countries\n"
        "(missing/negative Q4 values excluded)",
        transform=ax.transAxes,
        ha="right",
        va="bottom",
        fontsize=8,
        color="gray",
    )

    fig.tight_layout()
    fig.savefig(OUT_PNG, dpi=150)
    print(f"[{ts()}] Saved plot to {OUT_PNG}.")

    print("\nTop 5 countries (highest share):")
    print(grouped.sort_values("pct_important", ascending=False).head(5)[[country_col, "pct_important", "n"]])
    print("\nBottom 5 countries (lowest share):")
    print(grouped.head(5)[[country_col, "pct_important", "n"]])


if __name__ == "__main__":
    main()
