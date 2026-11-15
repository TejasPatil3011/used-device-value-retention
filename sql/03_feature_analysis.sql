-- ==============================================================================
-- File: sql/03_feature_analysis.sql
-- Description: Analyzes how key features (5G, RAM, screen size, OS) impact resale prices.
-- Rules: Requires at least 30 devices per group (HAVING COUNT(*) >= 30).
-- ==============================================================================

-- Business Question: How do device count, average price ratio, and average used price compare between 5G-enabled and non-5G devices?
-- Filter requirement: Requires at least 30 devices per connectivity cohort (HAVING COUNT(*) >= 30).
SELECT
    CASE WHEN has_5g = 1 THEN '5G Enabled' ELSE 'No 5G' END AS connectivity_5g,
    COUNT(*) AS device_count,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(normalized_used_price), 4) AS avg_used_price
FROM used_devices_clean
GROUP BY has_5g
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY has_5g DESC;
-- Takeaway: 5G devices achieve higher absolute used prices (5.2255 vs 4.3251) but lower value retention (price_ratio 0.3832 vs 0.4518 for non-5G); note that 5G devices represent a small cohort (n=152, 4.4% of total).

---

-- Business Question: How do device count, average price ratio, and average used price vary across RAM tiers (<=2 GB, 3-4 GB, 6+ GB)?
-- Filter requirement: Requires at least 30 devices per RAM tier (HAVING COUNT(*) >= 30).
SELECT
    CASE 
        WHEN ram <= 2 THEN '<=2 GB'
        WHEN ram <= 4 THEN '3-4 GB'
        ELSE '6+ GB'
    END AS ram_tier,
    COUNT(*) AS device_count,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(normalized_used_price), 4) AS avg_used_price
FROM used_devices_clean
GROUP BY 
    CASE 
        WHEN ram <= 2 THEN '<=2 GB'
        WHEN ram <= 4 THEN '3-4 GB'
        ELSE '6+ GB'
    END
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY 
    CASE 
        WHEN ram <= 2 THEN 1
        WHEN ram <= 4 THEN 2
        ELSE 3
    END ASC;
-- Takeaway: Average used price scales directly with RAM tier (3.6654 for <=2 GB, 4.3462 for 3-4 GB, 5.1262 for 6+ GB), whereas <=2 GB devices show higher retention (0.5538, n=252) compared to 3-4 GB (0.4412, n=2900) and 6+ GB (0.4347, n=302).

---

-- Business Question: How do device count, average price ratio, and average used price compare between large screen (>= 20 cm) and standard screen devices?
-- Filter requirement: Requires at least 30 devices per screen tier (HAVING COUNT(*) >= 30).
SELECT
    CASE WHEN large_screen = 1 THEN 'Large Screen (>=20cm)' ELSE 'Standard Screen (<20cm)' END AS screen_category,
    COUNT(*) AS device_count,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(normalized_used_price), 4) AS avg_used_price
FROM used_devices_clean
GROUP BY large_screen
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY large_screen DESC;
-- Takeaway: Large-screen devices (>=20 cm) hold a premium in both average used price (4.8171 vs 4.3299) and value retention (0.4760 vs 0.4467) compared to standard screens; note that large-screen devices form a smaller group (n=247, 7.2%).

---

-- Business Question: How do device count, average price ratio, and average used price compare across operating systems?
-- Filter requirement: Requires at least 30 devices per OS group (HAVING COUNT(*) >= 30).
SELECT
    os,
    COUNT(*) AS device_count,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(normalized_used_price), 4) AS avg_used_price
FROM used_devices_clean
GROUP BY os
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY avg_price_ratio DESC;
-- Takeaway: 'Others' OS retains the highest value ratio (0.5048, avg price 3.3066, n=137), followed by Android (0.4493, avg price 4.4076, n=3214), Windows (0.4108, avg price 4.1545, n=67), and iOS (0.2668, avg price 4.9565, n=36); note iOS (n=36) and Windows (n=67) are small groups.
