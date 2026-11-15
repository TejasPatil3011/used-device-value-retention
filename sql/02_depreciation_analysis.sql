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

-- Business Question: How does price retention change as device age (in elapsed years) increases from newest to oldest?
-- Filter requirement: Requires at least 30 devices per age cohort (HAVING COUNT(*) >= 30).
SELECT
    device_age_years,
    COUNT(*) AS device_count,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(days_used), 1) AS avg_days_used
FROM used_devices_clean
GROUP BY device_age_years
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY device_age_years ASC;
-- Takeaway: 1-year-old devices retain the most value (price_ratio 0.5276, avg 229.3 days used, n=277), declining steadily as age increases up to 7-year-old (0.3967, n=642) and 8-year-old devices (0.3983, n=570).
