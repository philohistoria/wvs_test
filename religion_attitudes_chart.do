*! WVS Wave 7: national averages of attitudes toward religion.
*  Input : WVS_Cross-National_Wave_7_csv_v6_0.csv (v6.0, 65 countries, 2017-2022)
*  Output: wvs7_religion_*.png and wvs7_religion_country_means.csv
*
*  Items used (negative codes are missing throughout):
*    Q6   How important is religion in your life? 1 very ... 4 not at all
*    Q164 How important is God in your life?      1 not at all ... 10 very
*    Q171 How often do you attend religious services? 1 more than once a week,
*         2 once a week, 3 once a month, 4 only on special holy days,
*         5 once a year, 6 less often, 7 never
*    Q173 Are you a religious person? 1 religious, 2 not religious, 3 convinced atheist
*  All four are rescaled so that a higher score always means more religious.

clear all
set more off
version 17

local csv "WVS_Cross-National_Wave_7_csv_v6_0.csv"

*------------------------------------------------------------------ load data
import delimited "`csv'", varnames(1) case(lower) clear
keep b_country_alpha a_year w_weight q6 q164 q171 q173
rename b_country_alpha iso3

foreach v of varlist q6 q164 q171 q173 {
    replace `v' = . if `v' < 0
}

*------------------------------------------------------- religiosity measures
* Importance of religion, 0-100 (100 = very important)
gen relimp = 100 * (4 - q6) / 3
label var relimp "Importance of religion in life (0-100)"

* Importance of God, 1-10 as asked (10 = very important)
gen god = q164
label var god "Importance of God in life (1-10)"

* Attends religious services at least once a month (percent)
gen attend = 100 * (q171 <= 3) if !missing(q171)
label var attend "Attends religious services monthly or more (%)"

* Describes self as a religious person (percent)
gen relperson = 100 * (q173 == 1) if !missing(q173)
label var relperson "Describes self as a religious person (%)"

*--------------------------------------------------------- national averages
collapse (mean) relimp god attend relperson (count) n = relimp ///
         [aweight = w_weight], by(iso3)

* collapse overwrites variable labels with "(mean) x" - restore them
label var relimp    "Importance of religion in life (0-100)"
label var god       "Importance of God in life (1-10)"
label var attend    "Attends religious services monthly or more (%)"
label var relperson "Describes self as a religious person (%)"
label var n         "Respondents answering Q6"

* Readable country names (fall back to the ISO3 code if unmatched)
gen str32 country = iso3
foreach p in "AND Andorra" "ARG Argentina" "ARM Armenia" "AUS Australia" ///
    "BGD Bangladesh" "BOL Bolivia" "BRA Brazil" "CAN Canada" "CHL Chile" ///
    "CHN China" "COL Colombia" "CYP Cyprus" "CZE Czechia" "DEU Germany" ///
    "ECU Ecuador" "EGY Egypt" "ETH Ethiopia" "GBR United_Kingdom" ///
    "GRC Greece" "GTM Guatemala" "HKG Hong_Kong_SAR" "IDN Indonesia" ///
    "IND India" "IRN Iran" "IRQ Iraq" "JOR Jordan" "JPN Japan" ///
    "KAZ Kazakhstan" "KEN Kenya" "KGZ Kyrgyzstan" "KOR South_Korea" ///
    "LBN Lebanon" "LBY Libya" "MAC Macao_SAR" "MAR Morocco" "MDV Maldives" ///
    "MEX Mexico" "MMR Myanmar" "MNG Mongolia" "MYS Malaysia" "NGA Nigeria" ///
    "NIC Nicaragua" "NIR Northern_Ireland" "NLD Netherlands" ///
    "NZL New_Zealand" "PAK Pakistan" "PER Peru" "PHL Philippines" ///
    "PRI Puerto_Rico" "ROU Romania" "RUS Russia" "SGP Singapore" ///
    "SRB Serbia" "SVK Slovakia" "THA Thailand" "TJK Tajikistan" ///
    "TUN Tunisia" "TUR Turkey" "TWN Taiwan_ROC" "UKR Ukraine" ///
    "URY Uruguay" "USA United_States" "UZB Uzbekistan" "VEN Venezuela" ///
    "VNM Vietnam" "ZWE Zimbabwe" {
    local code : word 1 of `p'
    local name : word 2 of `p'
    replace country = subinstr("`name'", "_", " ", .) if iso3 == "`code'"
}
label var country "Country"

order iso3 country relimp god attend relperson n
sort relimp
list country relimp god attend relperson in 1/5, noobs abbrev(12)
list country relimp god attend relperson in -5/l, noobs abbrev(12)
export delimited using "wvs7_religion_country_means.csv", replace

*-------------------------------------------------------------------- figures
* One horizontal bar per country, sorted from most to least religious.
local i = 0
foreach v in relimp god attend relperson {
    local ++i
    local ttl : variable label `v'
    * Some items were not fielded everywhere (e.g. Q164 in Iraq); drop those.
    count if missing(`v')
    if r(N) > 0 {
        display as text "`v' missing for:"
        list country if missing(`v'), noobs
    }
    graph hbar (asis) `v' if !missing(`v'), over(country, sort(`v') descending ///
            label(labsize(vsmall))) ///
        bar(1, color("42 120 214")) ///
        ytitle("`ttl'", size(small)) ///
        title("Attitudes toward religion", size(medsmall)) ///
        subtitle("`ttl'" "Country means, World Values Survey Wave 7 (2017-2022)", ///
            size(vsmall)) ///
        note("Weighted by W_WEIGHT. Higher values = more religious.", ///
            size(vsmall)) ///
        ysize(9) xsize(6) scheme(s1color) name(g`i', replace)
    graph export "wvs7_religion_`v'.png", replace width(1600)
}

display as text "Countries: " _N
