#!/usr/bin/env python3
"""
WVS Wave 7: share of respondents saying religion is "very important" or
"rather important" in life (Q6), by country.

Q6: "Important in life: Religion"
    1 = Very important
    2 = Rather important
    3 = Not very important
    4 = Not at all important
    negative values = missing

Output: wvs7_religion_importance_by_country_new.png
"""
import datetime as dt
import pandas as pd
import matplotlib.pyplot as plt

INPUT_CSV = "WVS_Cross-National_Wave_7_csv_v6_0.csv"
OUTPUT_PNG = "wvs7_religion_importance_by_country_new.png"


def ts():
    return dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def main():
    print(f"[{ts()}] Starting: loading data from {INPUT_CSV}")
    usecols = ["B_COUNTRY", "B_COUNTRY_ALPHA", "Q6"]
    df = pd.read_csv(INPUT_CSV, usecols=usecols, low_memory=False)
    print(f"[{ts()}] Finished loading data: {len(df):,} rows")

    country_col = "B_COUNTRY_ALPHA" if "B_COUNTRY_ALPHA" in df.columns else "B_COUNTRY"

    # Drop missing Q6 (negative codes = missing)
    valid = df[df["Q6"] >= 0].copy()
    n_dropped = len(df) - len(valid)
    print(f"[{ts()}] Dropped {n_dropped:,} rows with missing/negative Q6; "
          f"{len(valid):,} rows remain")

    valid["religion_important"] = valid["Q6"].isin([1, 2])

    summary = (
        valid.groupby(country_col)
        .agg(share=("religion_important", "mean"), n=("religion_important", "size"))
        .reset_index()
        .sort_values("share", ascending=True)
    )
    summary["share_pct"] = summary["share"] * 100

    n_countries = len(summary)
    total_n = summary["n"].sum()
    print(f"[{ts()}] Computed shares for {n_countries} countries "
          f"(total N = {total_n:,})")

    top3 = summary.sort_values("share", ascending=False).head(3)
    bottom3 = summary.sort_values("share", ascending=True).head(3)
    print(f"[{ts()}] Top 3 countries by share: "
          f"{list(zip(top3[country_col], top3['share_pct'].round(1)))}")
    print(f"[{ts()}] Bottom 3 countries by share: "
          f"{list(zip(bottom3[country_col], bottom3['share_pct'].round(1)))}")

    print(f"[{ts()}] Starting plot")
    fig_height = max(8, n_countries * 0.28)
    fig, ax = plt.subplots(figsize=(10, fig_height))

    ax.barh(summary[country_col], summary["share_pct"], color="#4C72B0")
    ax.set_xlabel("Share saying religion is 'very' or 'rather' important (%)")
    ax.set_ylabel("Country")
    ax.set_title(
        "WVS Wave 7: Importance of Religion in Life, by Country\n"
        f"(Q6 in {{1,2}} = very/rather important; N = {total_n:,} respondents "
        f"across {n_countries} countries)"
    )
    ax.set_xlim(0, 100)
    ax.tick_params(axis="y", labelsize=6)
    ax.grid(axis="x", linestyle="--", alpha=0.4)

    fig.tight_layout()
    fig.savefig(OUTPUT_PNG, dpi=150)
    print(f"[{ts()}] Finished plot; saved to {OUTPUT_PNG}")


if __name__ == "__main__":
    main()
