use akshay;
show tables;
select *from leads_master;
----------------------------------------------------------------------------------------------------------

SELECT 
    DATE_FORMAT(
        STR_TO_DATE(TRIM(first_contact_date), '%d-%m-%Y %H:%i:%s'),
        '%Y-%m'
    ) AS month,
    COUNT(*) AS total_leads,
    SUM(business_segment IS NOT NULL AND business_segment <> '') AS qualified,
    SUM(won_date IS NOT NULL) AS converted,
    ROUND(
        (SUM(won_date IS NOT NULL) / COUNT(*)) * 100,
        2
    ) AS conversion_rate_pct
FROM `leads_master`
WHERE first_contact_date IS NOT NULL
  AND first_contact_date <> ''
  AND STR_TO_DATE(TRIM(first_contact_date), '%d-%m-%Y %H:%i:%s') IS NOT NULL
GROUP BY DATE_FORMAT(STR_TO_DATE(TRIM(first_contact_date), '%d-%m-%Y %H:%i:%s'), '%Y-%m')
ORDER BY month;
-------------------------------------------------------------------------------------------------------------------------
SELECT 
    DATE_FORMAT(STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s'), '%Y-%m') AS cohort_month,
    COUNT(*) AS total_mqls,
    SUM(CASE 
        WHEN won_date IS NOT NULL 
             AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
             AND DATEDIFF(
                    STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'), 
                    STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
                 ) <= 7 
        THEN 1 ELSE 0 
    END) AS converted_7days,
    ROUND(
        100.0 * SUM(CASE 
            WHEN won_date IS NOT NULL 
                 AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
                 AND DATEDIFF(
                        STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'), 
                        STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
                     ) <= 7 
            THEN 1 ELSE 0 
        END) / COUNT(*), 2
    ) AS conversion_rate_7days_pct,
    SUM(CASE 
        WHEN won_date IS NOT NULL 
             AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
             AND DATEDIFF(
                    STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'), 
                    STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
                 ) <= 30 
        THEN 1 ELSE 0 
    END) AS converted_30days,
    ROUND(
        100.0 * SUM(CASE 
            WHEN won_date IS NOT NULL 
                 AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
                 AND DATEDIFF(
                        STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'), 
                        STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
                     ) <= 30 
            THEN 1 ELSE 0 
        END) / COUNT(*), 2
    ) AS conversion_rate_30days_pct
FROM leads_master
WHERE first_contact_date IS NOT NULL
  AND first_contact_date <> ''
  AND STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
GROUP BY cohort_month
ORDER BY cohort_month;
----------------------------------------------------------------------------------------------------------------
SELECT 
    origin,
    COUNT(*) AS mql_count,
    COUNT(CASE WHEN won_date IS NOT NULL 
                   AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL 
               THEN 1 END) AS converted_count,
    ROUND(AVG(CASE 
        WHEN won_date IS NOT NULL 
             AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
             AND STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
        THEN DATEDIFF(
                STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'),
                STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
             )
        END), 2) AS avg_days_to_conversion
FROM leads_master
WHERE first_contact_date IS NOT NULL
  AND STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
  AND origin IS NOT NULL
  AND origin != ''
GROUP BY origin
HAVING COUNT(*) >= 10
ORDER BY avg_days_to_conversion;



SELECT origin, 
       SUBSTRING_INDEX(
         SUBSTRING_INDEX(
           GROUP_CONCAT(DATEDIFF(
               STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'),
               STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
           ) ORDER BY DATEDIFF(
               STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'),
               STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
           )), ',', FLOOR(COUNT(*)/2)+1),
       ',', -1) AS median_days_to_conversion
FROM leads_master
WHERE first_contact_date IS NOT NULL
  AND won_date IS NOT NULL
  AND STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
  AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
GROUP BY origin;


SELECT 
    origin,
    COUNT(*) AS mql_count,
    COUNT(CASE WHEN won_date IS NOT NULL 
                   AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL 
               THEN 1 END) AS converted_count,
    ROUND(AVG(CASE 
        WHEN won_date IS NOT NULL 
             AND STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
             AND STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
        THEN DATEDIFF(
                STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s'),
                STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s')
             )
        END), 2) AS avg_days_to_conversion
FROM leads_master
WHERE first_contact_date IS NOT NULL
  AND STR_TO_DATE(first_contact_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
  AND origin IS NOT NULL
  AND origin != ''
GROUP BY origin
HAVING COUNT(*) >= 10
ORDER BY avg_days_to_conversion;
-----------------------------------------------------------------------------------------------------------------------------
SELECT 
    origin AS source,
    COUNT(*) AS total_mqls,

    SUM(
        CASE 
            WHEN STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL 
            THEN 1 ELSE 0 
        END
    ) AS converted,

    ROUND(
        100.0 *
        SUM(
            CASE 
                WHEN STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL 
                THEN 1 ELSE 0 
            END
        ) / COUNT(*),
        2
    ) AS conversion_rate_pct,

    ROUND(
        AVG(
            CASE 
                WHEN STR_TO_DATE(won_date, '%d-%m-%Y %H:%i:%s') IS NOT NULL
                     AND declared_monthly_revenue IS NOT NULL
                THEN declared_monthly_revenue
                ELSE NULL
            END
        ),
        2
    ) AS avg_monthly_revenue

FROM leads_master
WHERE origin IS NOT NULL
  AND origin != ''
GROUP BY origin
HAVING COUNT(*) >= 10
ORDER BY conversion_rate_pct DESC, total_mqls DESC;
---------------------------------------------------------------------------------------------------------------------------------
SELECT 
    mql_id,
    first_contact_date,
    won_date,
    'Won before first contact' AS anomaly_type,
    DATEDIFF(STR_TO_DATE(won_date, '%Y-%m-%d'), STR_TO_DATE(first_contact_date, '%Y-%m-%d')) AS days_diff
FROM leads_master
WHERE won_date IS NOT NULL 
  AND won_date != ''
  AND first_contact_date IS NOT NULL
  AND first_contact_date != ''
  AND STR_TO_DATE(won_date, '%Y-%m-%d') IS NOT NULL
  AND STR_TO_DATE(first_contact_date, '%Y-%m-%d') IS NOT NULL
  AND STR_TO_DATE(won_date, '%Y-%m-%d') < STR_TO_DATE(first_contact_date, '%Y-%m-%d');
  
  
  
  
  SELECT 
    mql_id,
    COUNT(*) AS duplicate_count,
    GROUP_CONCAT(mql_id) AS duplicate_ids
FROM leads_master
GROUP BY mql_id
HAVING COUNT(*) > 1;


SELECT 
    mql_id,
    CASE 
        WHEN origin IS NULL OR origin = '' THEN 'Missing origin'
        WHEN first_contact_date IS NULL THEN 'Missing first_contact_date'
        WHEN mql_id IS NULL OR mql_id = '' THEN 'Missing mql_id'
        ELSE 'OK'
    END AS data_quality_issue
FROM leads_master
WHERE origin IS NULL OR origin = ''
   OR first_contact_date IS NULL
   OR mql_id IS NULL OR mql_id = '';


SELECT 
    mql_id,
    won_date,
    seller_id,
    sdr_id,
    sr_id,
    'Converted but missing seller/sdr/sr info' AS anomaly_type
FROM leads_master
WHERE won_date IS NOT NULL
  AND (seller_id IS NULL OR seller_id = '' 
       OR sdr_id IS NULL OR sdr_id = ''
       OR sr_id IS NULL OR sr_id = '');
       
       
       SELECT 
    mql_id,
    declared_monthly_revenue,
    'Negative revenue' AS anomaly_type
FROM leads_master
WHERE declared_monthly_revenue < 0;


SELECT 
    mql_id,
    first_contact_date,
    won_date,
    business_segment,
    'Won but missing business_segment' AS anomaly_type
FROM leads_master
WHERE won_date IS NOT NULL
  AND (business_segment IS NULL OR business_segment = '');
  -----------------------------------------------------------------------------------------------------------------------------
