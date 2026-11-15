-- ==============================================================================
-- File: sql/01_brand_analysis.sql
-- Description: Analyzes device brand performance, value retention, and usage.
-- Rules: Excludes 'Others' from brand rankings; requires >= 30 devices per brand.
-- ==============================================================================

-- Business Question: What is the device count, average normalized used price, and average price retention ratio per brand, ranked by value retention?
-- Filter requirement: Excludes catch-all 'Others' and requires at least 30 devices per brand (HAVING COUNT(*) >= 30) for statistical reliability.
SELECT
    device_brand,
    COUNT(*) AS device_count,
    ROUND(AVG(normalized_used_price), 4) AS avg_normalized_used_price,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    RANK() OVER (ORDER BY AVG(price_ratio) DESC) AS retention_rank
FROM used_devices_clean
WHERE device_brand != 'Others'
GROUP BY device_brand
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY retention_rank ASC;
-- Takeaway: Across 26 qualifying brands (>=30 devices), Realme ranks #1 with the highest average retention (price_ratio 0.6439, n=41) and Apple ranks #26 with the lowest retention (0.2781, n=39), despite Apple having the highest average used price (5.0046).

---

-- Business Question: Which 5 brands achieve the highest value retention, and which 5 brands suffer the steepest value depreciation?
-- Filter requirement: Excludes catch-all 'Others' and requires at least 30 devices per brand (HAVING COUNT(*) >= 30).
WITH ranked_brands AS (
    SELECT
        device_brand,
        COUNT(*) AS device_count,
        ROUND(AVG(normalized_used_price), 4) AS avg_normalized_used_price,
        ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
        RANK() OVER (ORDER BY AVG(price_ratio) DESC) AS rank_desc,
        RANK() OVER (ORDER BY AVG(price_ratio) ASC) AS rank_asc
    FROM used_devices_clean
    WHERE device_brand != 'Others'
    GROUP BY device_brand
    HAVING COUNT(*) >= 30 -- Minimum sample size threshold
)
SELECT
    device_brand,
    device_count,
    avg_normalized_used_price,
    avg_price_ratio,
    CASE 
        WHEN rank_desc <= 5 THEN 'Top 5'
        ELSE 'Bottom 5'
    END AS tier,
    rank_desc AS retention_rank
FROM ranked_brands
WHERE rank_desc <= 5 OR rank_asc <= 5
ORDER BY rank_desc ASC;
-- Takeaway: The top 5 retention brands range from Realme (0.6439, n=41) to Nokia (0.4981, n=106), while the bottom 5 range from Samsung (0.3887, n=341) down to Apple (0.2781, n=39); note that Realme (n=41) and Apple (n=39) are relatively small cohorts.

---

-- Business Question: What is each major brand's overall market share of devices in the catalog, and what is their average usage duration (days_used)?
-- Filter requirement: Excludes catch-all 'Others' and requires at least 30 devices per brand (HAVING COUNT(*) >= 30).
SELECT
    device_brand,
    COUNT(*) AS device_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM used_devices_clean), 2) AS market_share_pct,
    ROUND(AVG(days_used), 1) AS avg_days_used,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio
FROM used_devices_clean
WHERE device_brand != 'Others'
GROUP BY device_brand
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY device_count DESC;
-- Takeaway: Samsung leads catalog volume at 9.87% (341 devices, avg 702.2 days used, retention 0.3887), while top-retention Realme accounts for only 1.19% (41 devices) with substantially lower usage duration (avg 313.4 days used).
