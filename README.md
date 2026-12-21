# Used Device Price & Depreciation Analysis

An end-to-end data analysis and predictive modeling project examining used phone and tablet pricing and depreciation patterns across 3,454 devices from the ReCell dataset.

## Project Structure

- `data/`
  - `raw/`: Original dataset (immutable reference).
  - `clean/`: Cleaned and engineered CSV tables (`used_devices_v1.csv`, `used_devices_clean.csv`).
  - `used_devices.db`: SQLite database storing relational representations (not committed to Git; rebuilt by the scripts in `sql/`).
- `notebooks/`
  - `01_load_and_inspect.ipynb`: Initial dataset ingestion, column audit, and schema validation.
  - `02_cleaning.ipynb`: Missing value imputation and feature engineering.
  - `03_eda.ipynb`: Exploratory data analysis, distributions, and correlation profiling.
  - `04_modeling.ipynb`: Supervised price prediction, baseline benchmarking, cross-validation, permutation importance, and subset error evaluation.
  - `05_resale_score.ipynb`: Controlled out-of-fold residual analysis evaluating brand deviations after adjusting for 14 physical and economic controls.
- `sql/`: Structured SQL queries and automated runner (`run_query.py`) analyzing brand retention, depreciation timelines, hardware tiers, and controlled comparisons.
- `reports/`:
  - `figures/`: Diagnostic visual artifacts and plots (`01_price_distributions.png` through `11_brand_residuals.png`).
  - `insights.md`: Comprehensive analytical takeaways and cleaning decisions.

## Modeling & Methodological Notes

- **Target Variable**: `normalized_used_price` (prices are normalized and appear to be on a natural-log scale; this is an assumption, not confirmed).
- **Leakage Prevention**: `price_ratio` is excluded from the features because it is computed from the target. `device_age_years` (a copy of `release_year`) and `usage_bucket` (a binned version of `days_used`) are excluded because they duplicate other features.
- **Imputation Sequence**: Note that missing value imputation was performed on the entire dataset during data cleaning before train/test splitting, which introduces a small data leakage risk across splits.
- **Hyperparameter Tuning**: No tuning was performed; default settings were used (random forest with 300 trees, linear regression with standard scaling).
# Used Device Value Retention Analysis

SQL, Python and Power BI analysis of 3,454 used phones and tablets: how much of the new price devices keep, and what explains it.

![Dashboard overview](dashboard/screenshots/overview.png)

## Business question
A used-electronics marketplace needs to price devices fairly. This project asks: how much of its new price does a used device keep, and how does that depend on usage, original price, release year, features and brand? Built as research for a used-electronics marketplace idea.

## Data
ReCell used device dataset (Kaggle): 3,454 rows, 15 columns. Prices are normalized and appear to be natural logs (an assumption, not confirmed). There is no model-name column, and phones and tablets are mixed (screens of 20 cm or more are flagged as `large_screen`, 247 rows).

**Price ratio** = used price ÷ new price. All numbers below use medians unless stated.

The Power BI file is not included; see dashboard/screenshots/overview.png.

## Key findings
- **New price explains most of the used price.** On held-out data, new price alone gives R² 0.69. Adding specs, brand, OS, release year and usage reaches 0.84 (linear regression) and 0.85 (random forest), with a mean error of about 0.17 on the log-price scale (roughly 19% if prices are natural logs).
- **Pricier devices keep less of their value:** 53% in the cheapest price quartile vs 33% in the priciest (about 860 devices each).
- **Value falls during the first 400-600 days, then levels off at about 40-42%.** Usage in this data stops at 1,094 days, so nothing is known beyond that.
- **Newer releases keep more:** 37% for 2013 devices, 53% for 2020.
- **5G devices released in 2019-2020 keep less on average (0.38 vs 0.56)**, but they also cost more new. This is an association, not a cause.
- **Brand differences are small once controls are applied.** Raw brand rankings were driven by device age and price tier. After controlling for specs, release year, usage and new price, brand effects are mostly within ±3%, and 24 of 26 brand intervals include zero.

## Method
1. `01_load_and_inspect`: load, inspect and store the data in SQLite
2. `02_cleaning`: median imputation, new features (`price_ratio`, usage buckets, `large_screen`)
3. `sql/`: brand, depreciation and feature queries, then controlled comparisons (CTEs, window functions)
4. `03_eda`: distributions and 8 charts
5. `04_modeling`: baselines, linear regression, random forest, cross-validation, permutation importance
6. `05_resale_score`: brand effects from out-of-fold residuals with bootstrap intervals
7. `06_dashboard_exports` and `07_export_audit`: dashboard data, checked against SQL
8. `dashboard/`: dashboard data files, theme and screenshot

## Limitations
- Prices are normalized, and the log scale is assumed.
- No device condition, seller, region or model name, so brand effects absorb those.
- `days_used` stops at 1,094 days.
- Missing values were imputed before the train/test split (a small leakage risk), and no hyperparameters were tuned.
- Brand effects depend on the model (the two rankings correlate at 0.56), and some groups are small (Apple n=39, iOS n=36).
- These are associations, not causal effects.

## How to run
Download the dataset from Kaggle (Used Phones & Tablets Pricing Dataset by ahsan81) and save it as data/raw/used_device_data.csv. The dataset is not included in this repository.

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```
Run the notebooks in order. The SQLite database is rebuilt by `sql/load_to_sqlite.py` and `sql/01_load_clean_table.py`. The Power BI report is not included (it embeds the dataset); the screenshot above shows the dashboard. Notebook `06_dashboard_exports` regenerates the dashboard data files.

## Tools
Python (pandas, scikit-learn, seaborn), SQL (SQLite), Power BI, Git.