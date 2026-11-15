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

## Key findings

- **Original price tier is the primary driver of value retention**: Devices in the cheapest quartile (`price_q1`) retain 55.0% of their initial value (`log_gap = 0.6449`), whereas the priciest tier (`price_q4`) drops to 33.1% retention (`log_gap = 1.1629`), showing that percentage depreciation is structurally steeper for higher-priced hardware.
- **Brand retention advantages diminish under usage controls**: Realme initially ranked #1 overall due to having mostly newer devices (avg 313.4 days used), but dropped out when controlling for usage duration (400–999 days) with only 10 qualifying devices, leaving Xiaomi as the leader with 54.5% retention across 79 comparable devices.
- **Depreciation plateaus because active usage duration caps at three years**: While average usage duration tracks release year between 2017 and 2020 (229.3 to 714.0 days), older devices from 2013 to 2016 plateau at approximately 810 to 818 days with a strict ceiling at 1,094 days, explaining why price retention flattens past age four.
- **5G value retention is constrained by premium launch pricing**: In the 2019–2020 release window, 5G devices retained only 38.3% of their value compared to 56.0% for non-5G models, driven by 5G devices launching at significantly higher initial price points (avg normalized new price of 6.25 vs 5.28).
- **Apple exhibits high resale prices but low retention ratios across small cohorts**: Across all 39 Apple devices (including 3 recorded under `os = 'Others'`), annual retention trailed all-brand averages because every release cohort launched in the highest price tier and older cohorts accumulated extensive usage (up to 930.5 days).
