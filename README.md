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
