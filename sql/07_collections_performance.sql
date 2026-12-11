USE NovaTech_AR;
GO

-- 1. Collections Activity Overview

SELECT
    COUNT(*) AS total_collection_activities,

    COUNT(DISTINCT customer_id)
        AS customers_contacted,

    COUNT(DISTINCT assigned_analyst)
        AS total_analysts,

    SUM(
        CASE
            WHEN collection_status = 'Promise to Pay'
            THEN 1
            ELSE 0
        END
    ) AS total_payment_promises,

    SUM(
        CASE
            WHEN collection_status = 'Promise to Pay'
            THEN COALESCE(promised_amount, 0)
            ELSE 0
        END
    ) AS total_promised_amount

FROM dbo.collections

WHERE contact_date <= '20261231';

-- 2. Collections Status Distribution

SELECT
    collection_status,

    COUNT(*) AS activity_count,

    COUNT(DISTINCT customer_id)
        AS customer_count,

    CAST(
        100.0 * COUNT(*)
        / NULLIF(SUM(COUNT(*)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS percentage_of_activities

FROM dbo.collections

WHERE contact_date <= '20261231'

GROUP BY collection_status

ORDER BY activity_count DESC;