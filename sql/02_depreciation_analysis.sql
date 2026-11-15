-- ==============================================================================
-- File: sql/02_depreciation_analysis.sql
-- Description: Analyzes price retention across usage duration, release years, and age.
-- Rules: Requires at least 30 devices per group (HAVING COUNT(*) >= 30).
-- ==============================================================================

-- Business Question: How does value retention (price_ratio) and average days used progress across ordered usage duration buckets?
-- Filter requirement: Requires at least 30 devices per bucket (HAVING COUNT(*) >= 30).
SELECT
    usage_bucket,
    COUNT(*) AS device_count,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(days_used), 1) AS avg_days_used
FROM used_devices_clean
GROUP BY usage_bucket
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY 
    CASE usage_bucket
        WHEN '0-199' THEN 1
        WHEN '200-399' THEN 2
        WHEN '400-599' THEN 3
        WHEN '600-799' THEN 4
        WHEN '800-999' THEN 5
        WHEN '1000+' THEN 6
        ELSE 7
    END ASC;
-- Takeaway: Value retention peaks in 200-399 days (price_ratio 0.5259, avg 297.4 days, n=468) and falls to 0.4589 in 400-599 days, then plateaus between 0.4305 (600-799 days) and 0.4229 (1000+ days, n=361).

---

-- Business Question: What is the average value retention by release year, and how much did retention change compared to the preceding year?
-- Filter requirement: Requires at least 30 devices per release year (HAVING COUNT(*) >= 30).
WITH yearly_retention AS (
    SELECT
        release_year,
        COUNT(*) AS device_count,
        ROUND(AVG(price_ratio), 4) AS avg_price_ratio
    FROM used_devices_clean
    GROUP BY release_year
    HAVING COUNT(*) >= 30 -- Minimum sample size threshold
)
SELECT
    release_year,
    device_count,
    avg_price_ratio,
    ROUND(avg_price_ratio - LAG(avg_price_ratio) OVER (ORDER BY release_year ASC), 4) AS yoy_retention_change
FROM yearly_retention
ORDER BY release_year ASC;
-- Takeaway: Newer release years show higher value retention, rising from 0.3983 in 2013 to 0.5276 in 2020 (+0.0082 vs 2019), with the sharpest single-year gain occurring between 2018 (0.4585) and 2019 (0.5194, +0.0609).

---

-- Business Question: Does days_used track device age across release years?
-- Filter requirement: Requires at least 30 devices per release year (HAVING COUNT(*) >= 30).
SELECT
    release_year,
    COUNT(*) AS device_count,
    ROUND(AVG(days_used), 1) AS avg_days_used,
    MIN(days_used) AS min_days_used,
    MAX(days_used) AS max_days_used
FROM used_devices_clean
GROUP BY release_year
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY release_year ASC;
-- Takeaway: Average days_used tracks release year only between 2017 and 2020 (rising from 229.3 to 714.0 days), but plateaus between 809.9 and 818.3 days for devices released from 2013 to 2016, with maximum usage capped at 1,094 days.
