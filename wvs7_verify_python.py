#!/usr/bin/env python3
"""
Python verification script for WVS-7 country-level shares.
Computes, per B_COUNTRY_ALPHA:
  - share_religion_important = share with Q6 in {1,2} (dropping Q6<0)
  - share_politics_important = share with Q4 in {1,2} (dropping Q4<0)
  - share_sport_active = share with Q98 == 2 (dropping Q98<0)
"""
import datetime
import pandas as pd

CSV_IN = "/Users/han/Downloads/wvs_test/WVS_Cross-National_Wave_7_csv_v6_0.csv"
CSV_OUT = "/Users/han/Downloads/wvs_test/wvs7_verify_python.csv"


def ts():
    return datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def main():
    print(f"[{ts()}] Starting load of {CSV_IN}")
    df = pd.read_csv(
        CSV_IN,
        usecols=["B_COUNTRY_ALPHA", "Q4", "Q6", "Q98"],
        low_memory=False,
    )
    print(f"[{ts()}] Finished load: {len(df)} rows, {df['B_COUNTRY_ALPHA'].nunique()} unique countries")

    results = []
    for country, g in df.groupby("B_COUNTRY_ALPHA"):
        q6 = g["Q6"]
        q6_valid = q6[q6 >= 0]
        n_religion = len(q6_valid)
        share_religion = (q6_valid.isin([1, 2])).sum() / n_religion if n_religion > 0 else float("nan")

        q4 = g["Q4"]
        q4_valid = q4[q4 >= 0]
        n_politics = len(q4_valid)
        share_politics = (q4_valid.isin([1, 2])).sum() / n_politics if n_politics > 0 else float("nan")

        q98 = g["Q98"]
        q98_valid = q98[q98 >= 0]
        n_sport = len(q98_valid)
        share_sport = (q98_valid == 2).sum() / n_sport if n_sport > 0 else float("nan")

        results.append({
            "country": country,
            "share_religion_important": round(share_religion, 6),
            "n_religion": n_religion,
            "share_politics_important": round(share_politics, 6),
            "n_politics": n_politics,
            "share_sport_active": round(share_sport, 6),
            "n_sport": n_sport,
        })

    out = pd.DataFrame(results).sort_values("country").reset_index(drop=True)

    print(f"[{ts()}] Starting write of {CSV_OUT}")
    out.to_csv(CSV_OUT, index=False)
    print(f"[{ts()}] Finished write: {len(out)} rows")

    print(f"[{ts()}] Overall valid N (religion): {out['n_religion'].sum()}")
    print(f"[{ts()}] Overall valid N (politics): {out['n_politics'].sum()}")
    print(f"[{ts()}] Overall valid N (sport): {out['n_sport'].sum()}")
    print(out.head(3).to_string(index=False))


if __name__ == "__main__":
    main()
