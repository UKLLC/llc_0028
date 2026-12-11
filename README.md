# llc_0028
Identifying clusters of COVID-19 and Long Covid symptoms

We would like to understand if symptoms of COVID-19 and Long COVID group together. We want to answer questions like “does having COVID-19 with a cough make it more likely that you will lose your sense of smell?” We will do this by combining data from 15 studies into one large dataset. The dataset will have information about when a person had COVID-19 and what symptoms they had. It will also include age, sex and ethnicity. We will group people according to their symptoms and to find out if age, sex, ethnicity or time since COVID infection makes a person more likely to have a group of symptoms. 
Other researchers have done a similar project in 9 of the 15 studies separately. They found two groups of symptoms. We will replicate their analysis to confirm these findings, and then expand it to all 15 studies. If some symptom groups are less common, by combining data from 15 studies into one dataset, we are more likely to identify them. Knowing which symptoms group together may help doctors to diagnose Long COVID and improve the quality of life of people that have it.

Charlotte James charlotte.james@bristol.ac.uk 

---

## Repository structure

```
code/
  analysis/   Scripts to run the analysis in UK LLC.
  outputs/    Notebooks that turn results output from UK LLC into figures and tables.
outputs/
  raw/        Results output from UK LLC.
  derived/    Intermediate files created by code/outputs.
  figures/    Final figures (.pdf/.png) and tables (.csv)
```


## Analysis pipeline

```
 study databases (SQL)            EHR extracts (SGSS, GDPPR, HES, deaths)
        |                                   |
  00 variable dict                    05 collate EHR infection (Stata)
        |                                   |
  01 getvars -> 02 harmonise -> 03 aggregate        04 demographics
        \_______________|_____________________________/
                        06 create final dataset
                                  |
      +-------------+-------------+--------------+----------------+
      07 population  08 prevalence,  09 EHR vs     10 n symptoms   11 logistic regression
      description    status, corr.   self-report                    (symptom ~ covid status)
                                  |
                     12 Latent class analysis (R, poLCA)
                                  |
                     13a LCA model fit / 13b class symptom prevalence
                                  |
                     14 prepare regression data (add LCA class)
                                  |
                     15a-d Stata regressions (cluster ~ covariate)
                                  |
                     16 / 17 process Stata results -> aggregated CSVs
                                  |
                      ---- export aggregated results to outputs/raw ----
                                  |
                           code/outputs (figures and tables)
```

Inside the UK LLC, scripts need to be run in numerical order. Scripts with letter suffixes can be run in any order.

## `code/analysis`


| Script | Function |
| --- | --- |
| [`00_llc_0028_mkvardict_syntax_v1.ipynb`](code/analysis/00_llc_0028_mkvardict_syntax_v1.ipynb) | Builds the dictionary mapping each study's table name and variables (COVID yes/no, dates, symptoms, functional limitation) to harmonised values. |
| [`llc_0028_symplkup_syntax_v1.json`](code/analysis/llc_0028_symplkup_syntax_v1.json) | Lookup from each study's symptom names to the harmonised symptom names. Used by 02. |
| [`01_llc_0028_getvars_syntax_v1.ipynb`](code/analysis/01_llc_0028_getvars_syntax_v1.ipynb) | For each study, extracts COVID status, infection date, symptom date, symptoms and functional limitation. Derives time since COVID and covid status (none / < 12 wks / >= 12 wks). |
| [`02_llc_0028_harmonise_syntax_v1.ipynb`](code/analysis/02_llc_0028_harmonise_syntax_v1.ipynb) | Maps each study's symptom columns to harmonised names. |
| [`03_llc_0028_aggregate_syntax_v1.ipynb`](code/analysis/03_llc_0028_aggregate_syntax_v1.ipynb) | Stacks the per-study harmonised files into one dataset. |
| [`04_llc_0028_demographic_data_v1.ipynb`](code/analysis/04_llc_0028_demographic_data_v1.ipynb) | Extracts and harmonises age, sex and ethnicity. |
| [`05_llc_0028_collating_EHR_data_infection.do`](code/analysis/05_llc_0028_collating_EHR_data_infection.do) (Stata) | Appends SGSS, GDPPR, HES APC, HES CC and death records to find each participant's first EHR-recorded COVID-19 date (from 2020). |
| [`06_create_final_dataset_syntax_v2.ipynb`](code/analysis/06_create_final_dataset_syntax_v2.ipynb) | Merges symptoms (03), covariates (04), self-reported covid status/dates (01) and EHR dates (05). Derives functional-limitation categories, EHR status and a combined COVID-19 status. |
| [`07_population_description_syntax_v1.ipynb`](code/analysis/07_population_description_syntax_v1.ipynb) | Descriptive table of the population (age, sex, ethnicity, functional limitation, study) overall and by status, with disclosure control. |
| [`08_llc_0028_symptom_status_tables_syntax_v1.ipynb`](code/analysis/08_llc_0028_symptom_status_tables_syntax_v1.ipynb) | Symptom prevalence by study (all, no COVID, < 12 wks, >= 12 wks) with small-number suppression; COVID-19 status table; tetrachoric symptom correlations by COVID-19 status. |
| [`09_llc_0028_ehr_self_report_comparison_syntax_v1.ipynb`](code/analysis/09_llc_0028_ehr_self_report_comparison_syntax_v1.ipynb) | Cross-tabulates self-reported and EHR-derived COVID-19 status. |
| [`10_llc_0028_nsymptoms_syntax.ipynb`](code/analysis/10_llc_0028_nsymptoms_syntax.ipynb) | Number of people reporting more than *n* core symptoms, by study and COVID-19 status. |
| [`11_llc_0028_logregression_syntax_v1.Rmd`](code/analysis/11_llc_0028_logregression_syntax_v1.Rmd) (R) | Mixed-effects logistic regression (`lme4::glmer`, random intercept for study) of COVID-19 status on each core symptom: no COVID vs < 12 wks, and no COVID vs >= 12 wks. |
| [`12_llc_0028_LCA_pooled_syntax_completecase_v1.R`](code/analysis/12_llc_0028_LCA_pooled_syntax_completecase_v1.R) (R) | Latent class analysis (`poLCA`) on the 15 core symptoms, complete cases, fitting 1-10 classes. Run on four subsets: no COVID, < 12 wks, >= 12 wks, and all. Saves fit statistics (log-likelihood, AIC, BIC, entropy, etc.) and each participant's predicted class. |
| [`13a_llc_0028_lca_analysis_syntax.ipynb`](code/analysis/13a_llc_0028_lca_analysis_syntax.ipynb) | Reviews LCA model fit for each subset (no COVID, < 12 wks, >= 12 wks, all). Plots fit statistics against the number of classes. |
| [`13b_llc_0028_class_visualisations_syntax.ipynb`](code/analysis/13b_llc_0028_class_visualisations_syntax.ipynb) | Combines each participant's LCA class with their symptoms to calculate symptom prevalence within each class. Done for each subset model, and for the full-population model stratified by COVID-19 status. |
| [`14_llc_0028_mlr_prep_data_complete_syntax_v1.ipynb`](code/analysis/14_llc_0028_mlr_prep_data_complete_syntax_v1.ipynb) | Bins age, encodes missing ethnicity/functional limitation for Stata, and joins the LCA class to the master dataset for each subset. |
| [`15a_mlr_all_syntax_v1.do`](code/analysis/15a_mlr_all_syntax_v1.do) / [`15a_mnlogit_all.do`](code/analysis/15a_mnlogit_all.do)<br>[`15b_mlr_g12_syntax_v1.do`](code/analysis/15b_mlr_g12_syntax_v1.do) / [`15b_mnlogit_g12.do`](code/analysis/15b_mnlogit_g12.do)<br>[`15c_mlr_l12_syntax_v1.do`](code/analysis/15c_mlr_l12_syntax_v1.do) / [`15c_mnlogit_l12.do`](code/analysis/15c_mnlogit_l12.do)<br>[`15d_mlr_no_covid_syntax_v1.do`](code/analysis/15d_mlr_no_covid_syntax_v1.do) / [`15d_mnlogit_no_covid.do`](code/analysis/15d_mnlogit_no_covid.do) | Regress LCA class membership on sex, age category, ethnicity, functional limitation and covid status (one model pre covariate). 15a = all, 15b = >= 12 wks, 15c = < 12 wks, 15d = no COVID. Two versions of each exist (see below). |
| [`16_llc_0028_mlr_results_syntax_v2.ipynb`](code/analysis/16_llc_0028_mlr_results_syntax_v2.ipynb) | Converts the Stata Excel output to CSV, aggregates across classes and covariates. Logistic (`15*_mlr_*`) version. |
| [`17_llc_0028_mnlogit_results_syntax_v1.ipynb`](code/analysis/17_llc_0028_mnlogit_results_syntax_v1.ipynb) | As 16 for the multinomial (`15*_mnlogit_*`) results. 

**Two Stata model versions.** `15*_mlr_syntax_v1.do` fits a separate logit model for each cluster vs the reference group.
`15*_mnlogit_*.do` fits a multinomial logit instead.

## `code/outputs`

These notebooks read files from `outputs/raw` and write to `outputs/derived` and
`outputs/figures`. The notebooks should be run from `code/outputs`. `01` needs to be run first.

### Shared modules

| File | Function |
|---|---|
| [`config.py`](code/outputs/config.py) | Directory paths (`raw/`, `derived/`, `figures/`, created if missing), symptom label dictionary, covariate labels/order, and LCA class names for tables and figures. |
| [`figure_functions.py`](code/outputs/figure_functions.py) | Plot helpers: `process_symptom_data`, `prevplot` (class prevalence heatmaps), `map_cluster_numbers`, `transform_mnlogit`, `forest_plot`, `forest_plot_row`, `forest_plot_grid`. |
| [`table_functions.py`](code/outputs/table_functions.py) | Table helpers: `mnlogit_results_table`, `process_plot_data`, `table1`. |

### Notebooks

| Notebook | Function |
| --- | --- |
| [`01_symptom_correlations.ipynb`](code/outputs/01_symptom_correlations.ipynb) | Clustered heatmap of tetrachoric symptom correlations by COVID-19 status; saves the symptom ordering and label dict used by other notebooks. |
| [`02_symptom_or_plot.ipynb`](code/outputs/02_symptom_or_plot.ipynb) | Forest plot and table of odds ratios for each symptom, no COVID vs < 12 wks and vs >= 12 wks. |
| [`03_symptom_prevalence.ipynb`](code/outputs/03_symptom_prevalence.ipynb) | Symptom prevalence by study and covid status. |
| [`04_model_performance.ipynb`](code/outputs/04_model_performance.ipynb) | Compares LCA fit (information criteria etc.) for 1-10 classes across the four subsets. |
| [`05_prevalence_plots.ipynb`](code/outputs/05_prevalence_plots.ipynb) | Symptom prevalence in each LCA class, and class-profile tables. |
| [`05_b_prevalence_plots_categories.ipynb`](code/outputs/05_b_prevalence_plots_categories.ipynb) | As 05, but classes derived from the LCA fit to the full population and shown stratified by COVID-19 status. |
| [`06_logit_results_all.ipynb`](code/outputs/06_logit_results_all.ipynb) | Forest plot of associations of covariates with each class (logistic version), full population. |
| [`06_multinomial_logit_results_all.ipynb`](code/outputs/06_multinomial_logit_results_all.ipynb) | As above, multinomial version. |
| [`07_logit_results_categories.ipynb`](code/outputs/07_logit_results_categories.ipynb) | Forest plot of covariate associations with classes, split by no COVID / < 12 wks / >= 12 wks (logistic version). |
| [`07_multinomial_logit_results_categories.ipynb`](code/outputs/07_multinomial_logit_results_categories.ipynb) | As above, multinomial version. |
| [`08_tables.ipynb`](code/outputs/08_tables.ipynb) | Table 1, regression result tables (logistic version) and combined symptom prevalence table. |
| [`08_mnlogit_tables.ipynb`](code/outputs/08_mnlogit_tables.ipynb) | As 08 using the multinomial results. |

