-- ==============================================================================
-- File: sql/04_controlled_analysis.sql
-- Description: Controlled analysis evaluating price tier quartiles, usage-controlled
--              brand retention, generation-controlled 5G impact, and Apple device profile.
-- Rules: Excludes 'Others' from brand comparisons; requires >= 30 devices per group
--        unless explicitly exempted (5G flagged if < 30; Apple profile exempted).
-- ==============================================================================

-- Business Question: How do device count, average new price, average used price, log price gap (new - used), price retention ratio, and days used vary across original price quartiles (NTILE(4) on normalized_new_price)?
-- Requirement: Partition dataset into 4 equal quartiles from price_q1 (cheapest) to price_q4 (priciest).
WITH price_quartiles AS (
    SELECT
        normalized_new_price,
        normalized_used_price,
        price_ratio,
        days_used,
        NTILE(4) OVER (ORDER BY normalized_new_price ASC) AS quartile
    FROM used_devices_clean
)
SELECT
    CASE quartile
        WHEN 1 THEN 'price_q1 (cheapest)'
        WHEN 2 THEN 'price_q2'
        WHEN 3 THEN 'price_q3'
        WHEN 4 THEN 'price_q4 (priciest)'
    END AS price_quartile,
    COUNT(*) AS device_count,
    ROUND(AVG(normalized_new_price), 4) AS avg_normalized_new_price,
    ROUND(AVG(normalized_used_price), 4) AS avg_normalized_used_price,
    ROUND(AVG(normalized_new_price) - AVG(normalized_used_price), 4) AS log_gap,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(days_used), 1) AS avg_days_used
FROM price_quartiles
GROUP BY quartile
ORDER BY quartile ASC;
-- Takeaway: Across quartiles, log_gap widens from 0.6449 in price_q1 (avg new 4.3764, avg used 3.7315, price_ratio 0.5501, n=864) to 0.7624 in q2 (0.4898, n=864), 0.9038 in q3 (0.4247, n=863), and 1.1629 in price_q4 (avg new 6.0814, avg used 4.9185, price_ratio 0.3305, n=863), with avg days_used decreasing from 720.9 to 599.9.

---

-- Business Question: What is the brand retention ranking when controlling for usage duration by restricting to devices with 400 to 999 days used (usage_bucket IN ('400-599', '600-799', '800-999'))?
-- Filter requirement: Excludes catch-all 'Others' and requires at least 30 devices per brand (HAVING COUNT(*) >= 30) within the controlled usage range.
SELECT
    device_brand,
    COUNT(*) AS device_count,
    ROUND(AVG(days_used), 1) AS avg_days_used,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    RANK() OVER (ORDER BY AVG(price_ratio) DESC) AS retention_rank
FROM used_devices_clean
WHERE device_brand != 'Others'
  AND usage_bucket IN ('400-599', '600-799', '800-999')
GROUP BY device_brand
HAVING COUNT(*) >= 30 -- Minimum sample size threshold
ORDER BY retention_rank ASC;
-- Takeaway: Restricting to 400-999 days used leaves 21 brands with >=30 devices led by Xiaomi (0.5445, n=79), while 5 brands qualifying in overall rankings were excluded due to counts <30: Celkon (n=29), Apple (n=28), Lava (n=28), Spice (n=21), and Realme (n=10); Honor retained 48 devices (0.4766, rank 5).

---

-- Business Question: Which qualifying brands from the overall brand ranking were excluded from the usage-controlled comparison (400-999 days) due to having fewer than 30 devices in this range, and what are their device counts?
-- Filter requirement: Excludes catch-all 'Others'. Shows brands with >=30 total devices in the catalog that had <30 devices in the 400-999 day range.
WITH overall_qualifying_brands AS (
    SELECT device_brand
    FROM used_devices_clean
    WHERE device_brand != 'Others'
    GROUP BY device_brand
    HAVING COUNT(*) >= 30
),
controlled_counts AS (
    SELECT 
        device_brand,
        COUNT(*) AS device_count_400_to_999_days
    FROM used_devices_clean
    WHERE device_brand != 'Others'
      AND usage_bucket IN ('400-599', '600-799', '800-999')
    GROUP BY device_brand
)
SELECT 
    o.device_brand,
    COALESCE(c.device_count_400_to_999_days, 0) AS device_count_400_to_999_days
FROM overall_qualifying_brands o
LEFT JOIN controlled_counts c ON o.device_brand = c.device_brand
WHERE COALESCE(c.device_count_400_to_999_days, 0) < 30
ORDER BY device_count_400_to_999_days DESC, o.device_brand ASC;
-- Takeaway: Exactly 5 brands with >=30 total devices were excluded from 4b due to <30 devices in the 400-999 day range: Celkon (29), Apple (28), Lava (28), Spice (21), and Realme (10).

---

-- Business Question: When controlling for device generation by comparing only devices released in 2019 and 2020, how do 5G and non-5G devices compare in price retention, original price, and usage duration?
-- Filter requirement: Filter to release_year IN (2019, 2020). Marks groups with fewer than 30 devices as 'small sample'.
SELECT
    CASE WHEN has_5g = 1 THEN '5G Enabled' ELSE 'No 5G' END AS connectivity_5g,
    COUNT(*) AS device_count,
    ROUND(AVG(price_ratio), 4) AS avg_price_ratio,
    ROUND(AVG(normalized_new_price), 4) AS avg_normalized_new_price,
    ROUND(AVG(days_used), 1) AS avg_days_used,
    CASE 
        WHEN COUNT(*) < 30 THEN 'small sample (<30)'
        ELSE 'adequate sample (>=30)'
    END AS sample_size_note
FROM used_devices_clean
WHERE release_year IN (2019, 2020)
GROUP BY has_5g
ORDER BY has_5g DESC;
-- Takeaway: For 2019-2020 models, 5G devices had an avg price_ratio of 0.3832 (avg new 6.2517, avg 254.0 days, n=152) compared to 0.5596 for non-5G devices (avg new 5.2808, avg 323.7 days, n=571).

---

-- Business Question: For each release year and operating system, how does Apple's average price ratio compare with the all-brand average price ratio for that same release year?
-- Filter requirement: device_brand = 'Apple'. No minimum count threshold (displays all observed subgroups alongside yearly all-brand benchmark).
WITH all_brand_yearly AS (
    SELECT 
        release_year,
        ROUND(AVG(price_ratio), 4) AS all_brands_avg_price_ratio
    FROM used_devices_clean
    GROUP BY release_year
)
SELECT
    a.release_year,
    a.os,
    COUNT(*) AS device_count,
    ROUND(AVG(a.days_used), 1) AS avg_days_used,
    ROUND(AVG(a.normalized_new_price), 4) AS avg_normalized_new_price,
    ROUND(AVG(a.price_ratio), 4) AS apple_avg_price_ratio,
    y.all_brands_avg_price_ratio
FROM used_devices_clean a
JOIN all_brand_yearly y ON a.release_year = y.release_year
WHERE a.device_brand = 'Apple'
GROUP BY a.release_year, a.os
ORDER BY a.release_year ASC, a.os ASC;
-- Takeaway: Apple yearly price_ratio is lower than the all-brand average across each year: 2013 (0.2753 vs 0.3983, n=4), 2014 (0.1826 vs 0.3967, n=4), 2015 (0.2762 vs 0.4419, n=5), 2016 (0.2394 vs 0.4624, n=4), 2017 (0.2429 vs 0.4627, n=6), 2018 (0.3145 vs 0.4585, n=7), 2019 (iOS 0.2710 n=5, Others 0.5234 n=1 vs all-brand 0.5194), and 2020 (iOS 0.4217 n=1, Others 0.3584 n=2 vs all-brand 0.5276); 3 of the 39 Apple devices have os = 'Others'.
