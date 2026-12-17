# Income_Dis_Est_Ser16

## 1. Project Objective 

This repository prepares Estimates of the distribution of household level incomes in the San Diego region for the Series 16 Report.  Specifically, it produces predictions prediction of the probability that the forecasted mean household belongs to one of 14 income brackets.  From these predicted probabilities, we then find a best fit distribution (gamma, log normal, Weibull, Dagum, Singh-Maddala) and iterate over parameters to identify the best goodness of fit.   That distribution is then used to calculate forecasted median income.   Finally, the probabilities are then aggregated into 10 brackets for the purpose of simulation by Forecasts and Estimates.    

The repository contains a collection of R Markdown workbooks, design to create a reproducible data-processing workflow that can be easily replicated for future forecasts.  The final output is largely taken care of in workbook `07_final_dataset.Rmd` however the preceding workbooks are essential to clean data and document which one of several related limited dependent variable models has the most predictive power. 

**Development principles:**

- Process each dataset independently before combining datasets.
- Use shared configuration files for input/output directories; avoid hardcoded local paths and `setwd()`.
- Preserve existing analytical methods from previous iterations, document and review methodological changes separately.
- Parameterize global variables (e.g. year) and place all such parameters in the document preamble.
- Include data validation checks in every processing notebook.
- Keep original source data and generated outputs outside Git.
- Make small, logical commits and use pull requests for review.
- Document input sources, transformations, output schemas, and outstanding assumptions.
- Assign responsibility for production and any internal QA as well as proposed deadlines, update as needed. 

## 2. Repository Structure

Current and planned structure:

```text
Income_Dis_Est_Ser16/
├── notebooks/
│   ├── 01_ipums.Rmd     # Cleans the IPUMS data produces a usable CSV for future steps. 
│   ├── 02_full_model.Rmd      # Produces forecasts based on the full model (all variables for all brackets) ideally export results to an excel file automatically. 
│   ├── 03_bespoke_model.Rmd  # Reruns the full model and reruns each logit with only statistically significant variables, confirms by comparing F test and R squared
│   ├── 04_ppo_logit.Rmd     # Planned produces a partial parallel ordered logit. Uses a modified Wald test to determine which variables should use parallel trends. 
│   ├── 05_alternative_models.Rmd  # Reruns baseline and optional alternative models for eventual model selection. 
|   ├── 06_model_selection.Rmd # Planned, uses retroactive data to test which model has best predictive power
│   └── 07_final_dataset.Rmd   # Planned outputs final predicitons for Estimates and Forecasts
├── R/
│   └── load_config.R
├── config/
│   ├── default.yml
│   └── local.yml               # Local only; excluded from Git
├── docs/                       # Planned: data dictionary and methods
├── tests/                      # Planned: automated validation
├── data/
│   ├── raw/                    # Excluded from Git
│   └── processed/              # Excluded from Git
├── .gitignore                  # Tells github which files to ignore (local.yml. raw and processed data)
├── Income_Dis_Est_Ser16.Rproj
└── README.md
```
Notebooks should document each analytical stage. As processing becomes more complex, reusable functions should be moved into `R/` so they can be tested independently. 

## 3. Development Status and Next Steps

### Phase 1 — IPUMS Socioeconomic Data

**Status: Completed for 1 year ACS.**

Notebook: `notebooks/01_ipums.Rmd`

Outputs: 
- `IPUMS_HH_2019_ACS1Y.csv` 1-year household level data for 2019.
- `IPUMS_HH_2022_ACS1Y.csv` 1-year household level data for 2022.
- `IPUMS_HH_2024_ACS1Y.csv`  1-year household level data for 2024.
- `ACS_1year_means.csv` Survey weighted mean values of variables for each of the 1-year ACS datasets.
-  `ACS_1year_IncDis.csv` Total households per income category for each of the ACS years. 


Completed:
- [X] Load IPUMS metadata and microdata for 1 year ACS.
- [X] Filter to San Diego County.
- [X] Construct household level data (Children, Senior, Age).
- [X] Filter data to head of household level.
- [X] Adjust incomes to 2022 base year.
- [X] Create income catagory varriable.
- [X] Create separate binary indicator income category variables.
- [X] Export CSVs and verify successful read-back.
- [X] Review IPUMS person/household weighting assumptions.
- [X] Create IPUMS observed averages for 2019, 2022, 2024 for coefficents
- [X] Create IPUMS observed HH per income bracket for 2019, 2022, 2024
- [X] Review for any missing values.
- [X] Compare outputs against the legacy workflow.
      
Remaining:

- [ ] Parameterize workflow fully for future reuse.
- [ ] Add basic data-quality checks. (partial)
- [ ] Document variable definitions, temporal coverage, and known limitations.

### Phase 2 — Full model

**Status: Completed but room for improvements in parameterization and automatic checks.**

Source:  `IPUMS_HH_2019_ACS1Y.csv`, `IPUMS_HH_2022_ACS1Y.csv`, `IPUMS_HH_2024_ACS1Y.csv`,  `ACS_1year_means.csv`

Notebook: `notebooks/02_full_model.Rmd`

Output: `f02_logit.html` used for documentation on the outcomes of the individual logit, and multinomial logit models. 

Completed:
- [X] Load 2019 and 2024 data from csv.
- [X] Create complex survey design object accounting for weigthing.
- [X] Create a loop to run and store individual logit regressions using svy_glm and the complex survey design object for both 2019 and 2024 data.
- [X] Run multinomial logit regressions using svy_glm and the complex survey design object for both 2019 and 2024 data.
- [X] Use the ACS year means and the recovered coefficients to predict percentages for each household income catagory.
- [X]  Row sum the logit probabilities to ensure they are close to 1.
- [X]  Save the predicted percentages from both models as csv files for use in later steps.
      
Remaining:
 
- [ ] Parameterize workflow fully for future reuse.
- [ ] Document variable definitions, temporal coverage, and known limitations.

### Phase 3 — Bespoke model

**Status: Completed but room for improvements in parameterization and automatic checks.**

Source: `IPUMS_HH_2019_ACS1Y.csv`, `IPUMS_HH_2022_ACS1Y.csv`, `IPUMS_HH_2024_ACS1Y.csv`,  `ACS_1year_means.csv` 

Notebook: `notebooks/03_bespoke_model.Rmd`

Output: `03_bespoke.html` used for documentation on the outcomes of the individual logit vs the bespoke model.

Completed
- [X] Load 2019 and 2024 data from csv.
- [X] Create complex survey design object accounting for weigthing.
- [X] Create a loop to run and store individual logit regressions using svy_glm and the complex survey design object for both 2019 and 2024 data.
- [X] Create loopable model for regressions over income catagories.
- [X] For each income category, rerun the model with only the statistically signficiant varriables.
- [X] Compare the bespoke and full form R values for goodness of fit using RMSE, AIC, BIC, and Adjusted R squared values.
- [X] After selecting final models, input ACS mean values for independent variables and output predicted percentages.
- [X] Row sum the probabilities to ensure they are close to 1.
- [X] Export the predicted probabilities in CSV format for use later in the code.
- [X] Parameterize workflow fully for future reuse.
- [X] Export the model comparison tables to include in documentation files.
- [X] Document variable definitions, temporal coverage, and known limitations.

### Phase 4 Partial Proportional Odds (PPO Logit) model

**Status: Partially started as old code. Fourth Highest-priority new development task.**

Source: `IPUMS_HH_2019_ACS1Y.csv`, `IPUMS_HH_2022_ACS1Y.csv`, `IPUMS_HH_2024_ACS1Y.csv`,  `ACS_1year_means.csv`

Notebook: `notebooks/04_ppo_logit.Rmd`

Output: `04_ppo_logit.html` used for documentation about the PPO model including brant test, cross-tabulation of variables, and final model outputs.

Completed:
- [X] Load 2019 and 2024 data from csv.
- [X] Create complex survey design object accounting for weigthing.
- [X] Create a visual test with point estimates and coefficient bars to determine which variables to select as parellel or model specific.
- [X] Create a modified Wald test that incorporates weights from the complex survey design.
- [X] Based on visual and Wald test select variables to remain parallel and run the PPO model for each year.
- [X] After running the PPO models, input ACS mean values for independent variables and output predicted percentages.
- [X] Export the predicted probabilities in CSV format for use later in the code.
- [X] Parameterize workflow fully for future reuse.
- [X] Document variable definitions, temporal coverage, and known limitations.

### Phase 5 Alternative models

**Status: Complete **

Source: `IPUMS_HH_2019_ACS1Y.csv`, `IPUMS_HH_2022_ACS1Y.csv`, `IPUMS_HH_2024_ACS1Y.csv`,  `ACS_1year_means.csv`

Planned notebook: `notebooks/05_alternative_models.Rmd`

Expected output: 
 - `pred_hh_alt_models_1year.rds` - predicted values for all out of sample households for the alternative model.
 - `pred_hh_base_models_1year.rds` - predicted values for all out of sample households for the baseline model.
 - `pred_means_alt_models_1year.rds` predicted values for the mean household for the alternative model.
 - `pred_means_base_models_1year.rds`  predicted values for the mean household for the baseline model.
 -  `05_alternative.html` documentation of decision making around inclusion of alternative independent varriables.
       
Completed:
- [X] Load IPUMS csv data, means data, and observed distribution data.
- [X] Set up parameters to allow for easy specification of baseline and alternative models.
- [X] Create a function that runs all models using the complex survey design and saves the results in a large list object.
- [X] Create a function that produced out of sample predicted probabilities of income categories for individual households.
- [X] Create a function that produces out of sample predicted probabilities of income categories for the mean household.
- [X] Export the predicted mean and individual level probabilities as Rds files for model selection in workbook 06.
- [X] Export the run baseline and alternative formula tied to the predictions for later documentation in workbook 06.

### Phase 6 - Model Comparisons and Selection of Final Model 

**Status: Completed - some work needs to be done to fully parameterize the code and on hardcoding documentation **

Source: `pred_hh_alt_models_1year.rds`, `pred_hh_base_models_1year.rds`, `pred_means_alt_models_1year.rds`, `pred_means_base_models_1year.rds`, `ACS_1year_means.csv`, `ACS_1year_IncDis.csv`

Notebook: `notebooks/06_model_selection.Rmd`

Output: `06_model_selection.html` Documents the relative predictive power of each of the limited dependent variable models with baseline (and optionally alternative) specifications of independent variables to inform final model selection. 

Completed:
- [X] Load predictions from workbook 05 for the four models (logit, mlogit, bespoke, PPO) for each year, and the alternative specification if any.
- [X] Create a function to calculate the Ranked Probability Score (RPS) for each of the models based on individual household out of sample predictions. 
- [X] Create a function to calculate the Root Mean Squared Error (RMSE) for each of the models based on individual household out of sample predictions.
- [X] Create a function to calculate the RMSE for each of the models based on the mean predictions.
- [X] Include naive model where predicted numbers of households are the first year's distribution.
- [X] Create bar-graph for visual inspection of the model distirbtuions.
- [X] Create a Chi Squared test as an additional goodness of fit test.
- [X] Compare the goodness of fit for all models and use that to inform final model selection.
- [X] Document results in a short 1–2-page report as a PDF, outlining the choice of preferred model.
- [X] Document variable definitions and known limitations.



### Phase 7 Final predicted dataset

**Complete**

Source: `IPUMS_HH_2024_ACS1Y.csv`, `EF_HH_Means.csv`

Notebook: `notebooks/05_reproduction.Rmd`

Output: 
- `07_final.html` documents the forecasts, distribution selection, and final formula for the model.
- `Final/ef_hh_income_dis.csv` contains the percentage of households in each of E&F's 10 income groups. 
- `Final/median_hh_income.csv` contains the estimates of median HH income for each forecast year.
- `forecast_population_2025_2050.csv` contains the demographic and household forecast data extracted from the most up-to-date forecast run (run_id) in the Cohort Component Model for years 2025 through 2050.
- `EF means.xlsx` contains both the raw forecast data and the annual mean values of variables used as inputs to the E&F forecasting process.

Completed:
- [X] Load IPUMS csv data.
- [X] Parameterize model selection at the top of the document.
- [X] Create a function that calculates the preferred model predicted probabilities, takes in the REMI coefficents, predicted mean data, and IPUMS data.
- [X] Have the function apply REMI income growth to the underlying IPUMS data, update the complex survey device,  and then recalculate income catagories.
- [X] Have the function recalculate the coefficients for each predicted year.
- [X] Append all predictions into a single dataframe.
- [X] Iterate over parameter values to find the best fit distibution.
- [X] Compare distributional fit overall and at the tails with both goodness of fit and visual representations to select preferred distribution.
- [X] Use the selected distribution to calculate the median income for each forecast year. 
- [X] Create a new dataframe that is a reformat of the previous dataframe in line with the E&F preferred format, then export it as a CSV.
- [X] Export a second csv containing the median household income by forecast year. 
- [X]  Store both raw forecast data and summary means in EF means.xlsx.
- [X]  Validate extracted records against forecast control totals.
- [X]  Review variable consistency across forecast years.
- [X]  Document data sources, extraction queries, and processing steps.

 Remaining:
- [ ] Load forecast data from the SQL Server CohortComponentModel database.
- [ ] Identify the most recent available forecast run_id.
- [ ] Extract forecast records for years 2025 through 2050.
- [ ] Retrieve demographic variables including population, age, sex, ethnicity, household, group quarters, labor force, and household characteristics.
- [ ] Aggregate forecast outputs to the level required for the income model.
- [ ] Export the complete extracted forecast dataset as forecast_population_2025_2050.csv.
- [ ] Calculate annual means for all forecast variables used in the E&F forecasting framework.
  
## 4. Standard Workflow for Each Processing Stage

Each new notebook should follow the same organization:

1. **Setup:** Load required libraries and shared configuration.
2. **Load inputs:** Verify files exist and required fields are present.
3. **Process data:** Apply clearly documented cleaning and transformation steps.
4. **Aggregate or join:** Define the expected observation unit and unique keys.
5. **Validate:** Check coverage, duplicates, missing values, ranges, and totals.
6. **Export:** Save the processed dataset to the configured output directory.
7. **Verify output:** Reopen the output and confirm its schema and record count.
8. **Document:** Record methodology, known issues, and validation status.

Avoid clearing the entire R environment or depending on objects created by previous notebooks. Each notebook should be runnable independently using its configured inputs.

## 5. Definition of Done

A processing stage is ready for review when:

- [X] It runs successfully from a fresh R session with the required inputs available.
- [X] No developer-specific file paths or credentials are hardcoded.
- [X] Its input files and required packages are documented.
- [X] The output file, fields, units, and unique keys are documented.
- [ ] Validation checks have been executed and reviewed.
- [X] Historical-output comparison is completed where possible, or the reason it is pending is documented.
- [X] Known methodological issues are identified.
- [X] Generated datasets and local settings are excluded from Git.
- [X] Changes are committed on a feature branch and submitted through a pull request.

A successful execution alone does not establish that a dataset is analytically validated.

## 6. Git and Code Review Practices

Use one feature branch per processing stage or focused improvement.

Examples:
- `feat/ipums_data_prep`
- `feat/model_comparison`
- `docs/data-dictionary`

Recommended workflow:

1. Create a GitHub issue describing the task and acceptance criteria.
2. Create a feature branch.
3. Implement and locally test the changes.
4. Commit logical units of work with descriptive messages.
5. Open a pull request to the appropriate integration branch.
6. Include a summary of input data, output data, validation results, and outstanding issues.
7. Merge after review.

Example commit messages:
- `feat: add 2023 data to forecast evaluation`
- `feat: harmonize reproduction variable names`
- `test: add houshold serial uniqueness checks`
- `docs: document IPUMS data and weighting assumptions`

Once the initial repository reorganization is merged, new feature branches should normally be created from `main`.

## 7. Reproducibility and Repository Maintenance

Additional improvements to implement as the pipeline matures:

- [ ] Create an input/output data inventory in `docs/`.
- [ ] Introduce `renv` to record tested R package versions.
- [ ] Create reusable functions for common operations and validation.
- [ ] Add automated tests for stable data contracts and small representative fixtures.
- [ ] Document the sequence and dependencies of processing stages.
- [ ] Establish a consistent convention for file names and output schemas.
- [ ] Review archived scripts for hardcoded credentials; revoke or replace exposed keys and ensure secrets are not included in new code.
- [ ] Remove or consolidate obsolete code only after the replacement has been validated.
- [ ] Document the process for rebuilding the complete estimation dataset.

## 8. Immediate Staff Priorities

The next developer should focus on the following, in order:

1. Review the working IPUMS notebook and complete cleaning.
2. Create the various R markdown files with the appropriate structure (even if blank). 
3. Document any issues that require methodological decisions before changing the underlying calculations.
4. Confirm desired output formats with Estimates and Forcastes
5. Pull forecasted mean HH characteristics 

The initial goal is a reproducible and reviewable data-preparation pipeline, not a redesign of the statistical estimation methodology.
