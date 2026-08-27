*! AER-style exhibits for ONE variable: importance of religion in life.
*  Follows aer-tables-figures house style: booktabs rules, caption above the
*  table and below the figure, complete-sentence notes, vector (PDF) figure,
*  grayscale-legible, no color-only encoding.
*
*  Variable: WVS Wave 7 item Q6, "For each of the following, indicate how
*  important it is in your life: Religion." Asked 1 very important ... 4 not
*  at all important; negative codes are missing. Rescaled to a 0-100 index
*  running in the intuitive direction (100 = very important).
*
*  Exhibits: Table 1  tab1_religion_summary.tex
*            Figure 1 fig1_religion_country_means.pdf
*  Data     : religion_country_means_ci.csv

clear all
set more off
version 17
set linesize 200

di as text "=== START: $S_DATE $S_TIME ==="

local raw "/Users/han/Downloads/wvs_test/WVS_Cross-National_Wave_7_csv_v6_0.csv"
local out "/Users/han/Downloads/wvs_test/aer_exhibits"

*----------------------------------------------------------------- 1. load
di as text "--- import begin: $S_TIME ---"
import delimited "`raw'", varnames(1) case(lower) clear
di as text "--- import end:   $S_TIME  (N = " _N ") ---"

keep b_country_alpha w_weight q6
rename b_country_alpha iso3

* WVS negative codes: -1 don't know, -2 no answer, -4 not asked, -5 missing.
replace q6 = . if q6 < 0

*------------------------------------------------- 2. construct the variable
* 0-100 index, higher = religion more important.
gen double relimp = 100 * (4 - q6) / 3
label var relimp "Importance of religion (0-100)"

* Response-category indicators, for Panel A.
gen byte c1 = 100*(q6==1) if !missing(q6)
gen byte c2 = 100*(q6==2) if !missing(q6)
gen byte c3 = 100*(q6==3) if !missing(q6)
gen byte c4 = 100*(q6==4) if !missing(q6)
label var c1 "\quad Very important (\%)"
label var c2 "\quad Rather important (\%)"
label var c3 "\quad Not very important (\%)"
label var c4 "\quad Not at all important (\%)"

count if missing(q6)
local nmiss  = r(N)
local nmissc = string(r(N), "%12.0fc")
count if !missing(q6)
local nresp  = r(N)
local nrespc = string(r(N), "%12.0fc")
local ntotc  = string(`nresp' + `nmiss', "%12.0fc")

*--------------------------------------------- 3. country means with 95% CI
di as text "--- svy mean begin: $S_TIME ---"
encode iso3, gen(cid)
levelsof iso3, local(codes)
svyset [pweight = w_weight]
svy: mean relimp, over(cid)
di as text "--- svy mean end:   $S_TIME ---"

*----------------------------------------------------------- 4. Table 1
di as text "--- table begin: $S_TIME ---"
preserve

    * Panel A: pooled respondent level, within-country weights.
    eststo clear
    eststo panA: estpost tabstat c1 c2 c3 c4 relimp [aw = w_weight], ///
        statistics(mean sd) columns(statistics)

    * Panel B: the 66 country means, each country counted once.
    collapse (mean) relimp [aweight = w_weight], by(iso3)
    label var relimp "Country mean of the index"
    eststo panB: estpost tabstat relimp, ///
        statistics(mean sd min max) columns(statistics)
    local ncty = _N

restore

* Panel A fragment: opens the table, header, toprule.
esttab panA using "`out'/tab1_religion_summary.tex", replace ///
    fragment booktabs nomtitle nonumber label noobs nonotes ///
    cells("mean(fmt(1)) sd(fmt(1))") ///
    collabels(none) ///
    prehead("\begin{table}[t]" ///
            "  \centering" ///
            "  \caption{Importance of Religion in Life, World Values Survey Wave 7}" ///
            "  \label{tab:religion}" ///
            "  \begin{threeparttable}" ///
            "  \begin{tabular}{lcccc}" ///
            "  \toprule") ///
    posthead("  & Mean & SD & Min & Max \\" ///
             "  \midrule" ///
             "  \multicolumn{5}{l}{\textit{Panel A. Respondents, pooled across country samples}} \\") ///
    postfoot("")

* Panel B fragment: appends, then closes the table with the notes block.
esttab panB using "`out'/tab1_religion_summary.tex", append ///
    fragment booktabs nomtitle nonumber label noobs nonotes ///
    cells("mean(fmt(1)) sd(fmt(1)) min(fmt(1)) max(fmt(1))") ///
    collabels(none) ///
    prehead("  \multicolumn{5}{l}{\textit{Panel B. Country means, each country counted once}} \\") ///
    postfoot("  \midrule" ///
             "  Respondents & \multicolumn{4}{c}{`nrespc'} \\" ///
             "  Country samples & \multicolumn{4}{c}{`ncty'} \\" ///
             "  \bottomrule" ///
             "  \end{tabular}" ///
             "  \begin{tablenotes}[flushleft]" ///
             "  \footnotesize" ///
             "  \item Notes: The variable is World Values Survey item Q6, which asks respondents" ///
             "  how important religion is in their life on a four-point scale from very" ///
             "  important to not at all important. The index rescales that scale to run from" ///
             "  0 (not at all important) to 100 (very important) in equal steps, so it is an" ///
             "  ordinal scoring convention rather than a percentage. Panel A pools all" ///
             "  respondents and weights by the within-country design weight distributed" ///
             "  with the file; because the country samples are of similar size rather than" ///
             "  proportional to population, Panel A describes the pooled sample and is not an" ///
             "  estimate for the world population. Panel B treats each of the `ncty' country" ///
             "  samples as one observation. Sample: all respondents with a valid answer to Q6," ///
             "  `nrespc' of `ntotc' interviews conducted 2017--2022;" ///
             "  `nmiss' answers coded do not know, no answer, or missing are dropped." ///
             "  Source: World Values Survey Wave 7 cross-national file, version 6.0." ///
             "  \end{tablenotes}" ///
             "  \end{threeparttable}" ///
             "\end{table}")

di as text "--- table end: $S_TIME ---"

*------------------------------------------- 5. estimates into a dataset
di as text "--- extract begin: $S_TIME ---"

* esttab left its own e() behind - re-run the estimation we want to extract.
svy: mean relimp, over(cid)

local K = colsof(e(b))
matrix b  = e(b)'
matrix VV = vecdiag(e(V))'

clear
set obs `K'
svmat double b,  names(m)
svmat double VV, names(v)
gen double se = sqrt(v1)
gen double lo = m1 - invnormal(0.975)*se
gen double hi = m1 + invnormal(0.975)*se
rename m1 relimp_mean

* Attach the ISO3 codes in the order encode() assigned them.
gen str3 iso = ""
local j = 0
foreach c of local codes {
    local ++j
    replace iso = "`c'" in `j'
}

* Readable country names.
gen str24 cname = iso
foreach p in "AND Andorra" "ARG Argentina" "ARM Armenia" "AUS Australia" ///
    "BGD Bangladesh" "BOL Bolivia" "BRA Brazil" "CAN Canada" "CHL Chile" ///
    "CHN China" "COL Colombia" "CYP Cyprus" "CZE Czechia" "DEU Germany" ///
    "ECU Ecuador" "EGY Egypt" "ETH Ethiopia" "GBR Great_Britain" ///
    "GRC Greece" "GTM Guatemala" "HKG Hong_Kong" "IDN Indonesia" ///
    "IND India" "IRN Iran" "IRQ Iraq" "JOR Jordan" "JPN Japan" ///
    "KAZ Kazakhstan" "KEN Kenya" "KGZ Kyrgyzstan" "KOR South_Korea" ///
    "LBN Lebanon" "LBY Libya" "MAC Macao" "MAR Morocco" "MDV Maldives" ///
    "MEX Mexico" "MMR Myanmar" "MNG Mongolia" "MYS Malaysia" "NGA Nigeria" ///
    "NIC Nicaragua" "NIR Northern_Ireland" "NLD Netherlands" ///
    "NZL New_Zealand" "PAK Pakistan" "PER Peru" "PHL Philippines" ///
    "PRI Puerto_Rico" "ROU Romania" "RUS Russia" "SGP Singapore" ///
    "SRB Serbia" "SVK Slovakia" "THA Thailand" "TJK Tajikistan" ///
    "TUN Tunisia" "TUR Turkey" "TWN Taiwan" "UKR Ukraine" ///
    "URY Uruguay" "USA United_States" "UZB Uzbekistan" "VEN Venezuela" ///
    "VNM Vietnam" "ZWE Zimbabwe" {
    local code : word 1 of `p'
    local nm   : word 2 of `p'
    replace cname = subinstr("`nm'", "_", " ", .) if iso == "`code'"
}

keep iso cname relimp_mean se lo hi
order iso cname relimp_mean se lo hi
sort relimp_mean
list cname relimp_mean se lo hi in 1/5,  noobs abbrev(14)
list cname relimp_mean se lo hi in -5/l, noobs abbrev(14)
export delimited using "`out'/religion_country_means_ci.csv", replace
di as text "--- extract end: $S_TIME ---"

*----------------------------------------------------------- 6. Figure 1
di as text "--- figure begin: $S_TIME ---"

* Rank on the y axis, most religious at the top.
gen int rank = _N - _n + 1
* Build the y-axis value label from the country names.
capture label drop ctylab
forvalues i = 1/`=_N' {
    local r = rank[`i']
    local n = cname[`i']
    label define ctylab `r' "`n'", modify
}
label values rank ctylab

summarize se, meanonly
local mse = string(r(mean), "%4.2f")

twoway ///
    (rcap lo hi rank, horizontal lcolor(gs7) lwidth(thin) msize(vtiny)) ///
    (scatter rank relimp_mean, mcolor(black) msymbol(O) msize(vsmall)) ///
    , ///
    ylabel(1(1)`=_N', valuelabel labsize(tiny) angle(0) nogrid notick) ///
    ytitle("") ///
    xlabel(0(20)100, labsize(vsmall) grid glcolor(gs14) glwidth(vthin)) ///
    xscale(range(0 100)) ///
    xtitle("Importance of religion in life" ///
           "(0 = not at all important, 100 = very important)", ///
           size(vsmall) margin(t=2)) ///
    legend(off) ///
    graphregion(color(white) margin(l=1 r=5 t=2 b=2)) ///
    plotregion(margin(b=2 t=2) lcolor(gs10) lwidth(vthin)) ///
    ysize(9.5) xsize(6) scheme(s1mono)

graph export "`out'/fig1_religion_country_means.pdf", replace
graph export "`out'/fig1_religion_country_means.png", replace width(1400)
di as text "--- figure end: $S_TIME  (mean SE = `mse') ---"

di as text "=== DONE: $S_DATE $S_TIME ==="
