# Dashboard Data Dictionary

This document provides schema definitions and column-by-column descriptions for all tabular data files located in `dashboard/data/`.

---

## 1. `devices_scored.csv` (3,454 rows, 26 columns)
Granular, device-level dataset containing original specifications, engineered variables, price quartile assignments, model predictions, residuals, and UI grouping/filtering helper attributes.

- `device_brand`: Manufacturer brand name associated with the device (categorical).
- `os`: Primary operating system installed on the device (Android, iOS, Windows, Others).
- `screen_size`: Display diagonal dimension measured in centimetres.
- `has_4g`: Binary indicator; 1 if the device supports 4G cellular connectivity, 0 otherwise.
- `has_5g`: Binary indicator; 1 if the device supports 5G cellular connectivity, 0 otherwise.
- `rear_camera_mp`: Primary rear camera resolution in megapixels.
- `front_camera_mp`: Front-facing selfie camera resolution in megapixels.
- `internal_memory`: Built-in internal storage capacity in gigabytes (GB).
- `ram`: Random access memory capacity in gigabytes (GB).
- `battery`: Rated battery capacity in milliampere-hours (mAh).
- `weight`: Device weight measured in grams.
- `release_year`: Calendar year the device was originally released into the retail market.
- `days_used`: Number of days the device was active or used prior to resale listing.
- `normalized_used_price`: Normalized listing price of the used device on a natural log scale.
- `normalized_new_price`: Normalized original retail price of the new device on a natural log scale.
- `rear_camera_missing`: Binary flag; 1 if original rear camera spec was missing and imputed, 0 otherwise.
- `large_screen`: Binary indicator; 1 if `screen_size` is 20 cm or greater, 0 otherwise.
- `device_age_years`: Elapsed age in calendar years relative to the 2021 reference year (`2021 - release_year`).
- `price_ratio`: Estimated ratio of used price to new retail price (`exp(normalized_used_price - normalized_new_price)`).
- `usage_bucket`: Discrete wear bracket based on `days_used` ('0-199', '200-399', '400-599', '600-799', '800-999', '1000+').
- `price_quartile`: Original new price quartile from `pd.qcut` over `normalized_new_price` ('q1', 'q2', 'q3', 'q4').
- `usage_bucket_order`: Integer sorting index from 1 to 6 corresponding to `usage_bucket` ('0-199' = 1, ..., '1000+' = 6).
- `screen_group`: Categorical display label; "Large screen (20 cm+)" if `large_screen` is 1, else "Standard screen".
- `connectivity_5g`: Categorical display label; "5G" if `has_5g` is 1, else "No 5G".
- `rf_oof_prediction`: Out-of-fold predicted used price from a 5-fold cross-validated Random Forest using 14 hardware/temporal features (excluding brand and OS).
- `rf_residual`: Difference between actual used price and out-of-fold prediction (`normalized_used_price - rf_oof_prediction`) in log units.

---

## 2. `usage_summary.csv` (6 rows, 6 columns)
Aggregated price retention and usage metrics summarized across ordered usage buckets with numeric sorting order.

- `usage_bucket`: Discrete wear bracket based on duration of use ('0-199', '200-399', '400-599', '600-799', '800-999', '1000+').
- `usage_bucket_order`: Integer sorting index from 1 to 6 corresponding to the chronological usage bucket order.
- `n`: Total count of devices recorded within the usage bucket.
- `median_price_ratio`: Median price retention ratio (`price_ratio`) within the usage bucket.
- `mean_price_ratio`: Mean price retention ratio (`price_ratio`) within the usage bucket.
- `mean_days_used`: Average number of active days used recorded for devices in this bucket.

---

## 3. `release_year_summary.csv` (8 rows, 5 columns)
Aggregated price retention and usage statistics summarized by device release year (2013 to 2020).

- `release_year`: Calendar year of original device market release.
- `n`: Total count of devices recorded for that release year.
- `median_price_ratio`: Median price retention ratio (`price_ratio`) for devices from that release year.
- `mean_price_ratio`: Mean price retention ratio (`price_ratio`) for devices from that release year.
- `mean_days_used`: Average number of active days used recorded for devices from that release year.

---

## 4. `price_quartile_summary.csv` (4 rows, 6 columns)
Aggregated retail pricing, used pricing, and retention metrics across original retail price quartiles.

- `price_quartile`: Original new price quartile ('q1' cheapest to 'q4' priciest).
- `n`: Total count of devices in that price quartile.
- `mean_new_price`: Average normalized original new price (natural log scale) for devices in this quartile.
- `mean_used_price`: Average normalized listing used price (natural log scale) for devices in this quartile.
- `median_price_ratio`: Median price retention ratio (`price_ratio`) for devices in this quartile.
- `mean_price_ratio`: Mean price retention ratio (`price_ratio`) for devices in this quartile.

---

## 5. `brand_summary.csv` (26 rows, 14 columns)
Brand-level retention, usage, out-of-fold residuals, and bootstrap confidence intervals for brands with at least 30 devices (excluding 'Others').

- `device_brand`: Manufacturer brand name.
- `n`: Total number of devices recorded for this brand in the catalog.
- `median_price_ratio`: Median price retention ratio (`price_ratio`) across all devices of this brand.
- `mean_price_ratio`: Mean price retention ratio (`price_ratio`) across all devices of this brand.
- `mean_days_used`: Average duration of use in days across all devices of this brand.
- `n_400_999_days`: Count of devices for this brand falling within the 400 to 999 days of use window.
- `mean_price_ratio_400_999_days`: Mean price retention ratio for devices of this brand with 400 to 999 days of use.
- `n400_999_flag`: Sample size status flag for the 400 to 999 days subcohort; "small sample" if `n_400_999_days` is below 30, else "ok".
- `mean_rf_residual`: Average out-of-fold Random Forest pricing residual across all devices of this brand (log units).
- `ci_lower_residual`: Lower bound of the 95% bootstrap confidence interval for `mean_rf_residual` (1,000 resamples, seed 42).
- `ci_upper_residual`: Upper bound of the 95% bootstrap confidence interval for `mean_rf_residual` (1,000 resamples, seed 42).
- `approx_pct_mean`: Approximate percentage price deviation from model expectations computed as `exp(mean_rf_residual) - 1`.
- `approx_pct_ci_lower`: Lower bound of the 95% bootstrap confidence interval converted via `exp(ci_lower_residual) - 1`.
- `approx_pct_ci_upper`: Upper bound of the 95% bootstrap confidence interval converted via `exp(ci_upper_residual) - 1`.

---

## 6. `model_comparison.csv` (6 rows, 5 columns)
Performance metrics across baseline and predictive model specifications evaluated on the 20% holdout test partition ($n = 691$).

- `model`: Name and architecture of the evaluated regression model.
- `features`: Feature subset used for model training and prediction.
- `test_r2`: Coefficient of determination ($R^2$) measured on the held-out test partition.
- `test_rmse`: Root mean squared error measured on the held-out test partition (natural log units).
- `test_mae`: Mean absolute error measured on the held-out test partition (natural log units).
