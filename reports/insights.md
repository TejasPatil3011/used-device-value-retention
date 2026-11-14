# Used Device Price Analysis - Reports & Insights

## Cleaning decisions

- **Created `rear_camera_missing` indicator**: Flagged missing `rear_camera_mp` values with a binary indicator (1/0) to preserve structural missingness signals (such as devices without rear cameras) for predictive models.
- **Imputed `rear_camera_mp` hierarchically**: Filled missing rear camera values using the `device_brand` and `release_year` median, falling back to brand median and overall median, preserving year-over-year camera evolution within brands.
- **Imputed remaining hardware specifications by brand**: Filled missing `front_camera_mp`, `internal_memory`, `ram`, `battery`, and `weight` using `device_brand` medians (falling back to overall medians) to respect manufacturer hardware tiering.
- **Preserved extreme values without dropping or capping**: Kept values for `ram < 1`, `internal_memory < 1`, `battery > 8000`, and `weight > 500` untouched because distributions across `device_brand` (e.g., Nokia, Micromax, Celkon for sub-1 specs; Samsung, Lenovo, Apple for high battery/weight) and `os` (predominantly 'Others' for low specs; Android, iOS, Windows for high battery/weight) reflect legitimate manufacturer hardware segments rather than corrupted data.
- **Engineered `large_screen` feature**: Flagged devices with `screen_size >= 20` (measured in centimetres) as 1 (0 otherwise) to capture large-display hardware segments from brands such as Samsung, Huawei, Lenovo, and Apple.
- **Engineered `device_age_years` feature**: Calculated `2021 - release_year` to express release timing as elapsed age relative to the dataset reference year 2021.
- **Engineered `price_ratio` feature**: Computed `exp(normalized_used_price - normalized_new_price)` under the natural log price assumption to directly capture the fraction of original price retained upon resale.
- **Engineered `usage_bucket` feature**: Binned `days_used` into discrete tranches (`0-199`, `200-399`, `400-599`, `600-799`, `800-999`, `1000+`) to enable non-linear usage and wear analysis.
- **Verified completeness and row integrity**: Confirmed that all missing values were reduced to 0 across all 20 columns while preserving the exact original 3,454 row count.
