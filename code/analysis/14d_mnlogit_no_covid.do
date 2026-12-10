cd "S:/LLC_0028/data/cluster_comparison"
import delim using "no_covid_mlr_complete_dta.csv", clear

encode study, gen(study2)
replace age_cat_numeric = . if age_cat_numeric==99
replace functional_limitation_cat = . if functional_limitation_cat==-1
recode lca_cluster (-10=0)
xtset study2

cd "S:/LLC_0028/data/cluster_comparison/stata_results"


foreach var of varlist llc_sex age_cat_numeric llc_ethnic3 functional_limitation_cat covid_status{
	collect clear
	collect _r_b _r_se _r_ci _r_p: mlogit lca_cluster ib0. `var', rrr baseoutcome(0)
	collect layout (colname) (coleq#result)
	collect export cluster_`var'_no_complete.xlsx, replace
}