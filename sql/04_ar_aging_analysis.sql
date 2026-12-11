USE NovaTech_AR;
GO

-- 1. Accounts Receivable Aging Summary

SELECT
    aging_bucket,
    COUNT(*) AS invoice_count,
    COUNT(DISTINCT customer_id) AS customer_count,
    SUM(outstanding_balance) AS outstanding_balance,

    CAST(
        100.0 * SUM(outstanding_balance)
        / NULLIF(SUM(SUM(outstanding_balance)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS percentage_of_total_ar

FROM dbo.vw_ar_aging

WHERE outstanding_balance > 0

GROUP BY aging_bucket

ORDER BY
    CASE aging_bucket
        WHEN 'Current' THEN 1
        WHEN '1-30 Days' THEN 2
        WHEN '31-60 Days' THEN 3
        WHEN '61-90 Days' THEN 4
        WHEN '90+ Days' THEN 5
    END;

-- 2. Accounts Receivable KPIs

WITH ar_summary AS (
    SELECT
        CAST(SUM(outstanding_balance)
            AS DECIMAL(19,2)) AS total_ar,

        CAST(SUM(CASE
            WHEN days_past_due <= 0
            THEN outstanding_balance
            ELSE 0
        END) AS DECIMAL(19,2)) AS current_ar,

        CAST(SUM(CASE
            WHEN days_past_due > 0
            THEN outstanding_balance
            ELSE 0
        END) AS DECIMAL(19,2)) AS overdue_ar,

        CAST(SUM(CASE
            WHEN days_past_due > 90
            THEN outstanding_balance
            ELSE 0
        END) AS DECIMAL(19,2)) AS overdue_90_plus

    FROM dbo.vw_ar_aging
    WHERE outstanding_balance > 0
)

SELECT
    total_ar,
    current_ar,
    overdue_ar,
    overdue_90_plus,

    CAST(
        100.0 * overdue_ar / NULLIF(total_ar, 0)
        AS DECIMAL(10,2)
    ) AS overdue_percentage,

    CAST(
        100.0 * overdue_90_plus / NULLIF(total_ar, 0)
        AS DECIMAL(10,2)
    ) AS overdue_90_plus_percentage

FROM ar_summary;