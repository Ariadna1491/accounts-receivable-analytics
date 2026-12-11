USE NovaTech_AR;
GO

-- 1. Top 10 Customers by Outstanding Balance

SELECT TOP 10
    customer_id,
    customer_name,
    segment,
    industry,

    COUNT(*) AS outstanding_invoices,

    SUM(outstanding_balance) AS total_ar,

    SUM(
        CASE
            WHEN days_past_due > 0
            THEN outstanding_balance
            ELSE 0
        END
    ) AS overdue_ar,

    SUM(
        CASE
            WHEN days_past_due > 90
            THEN outstanding_balance
            ELSE 0
        END
    ) AS overdue_90_plus,

    MAX(days_past_due) AS max_days_past_due

FROM dbo.vw_ar_aging

WHERE outstanding_balance > 0

GROUP BY
    customer_id,
    customer_name,
    segment,
    industry

ORDER BY total_ar DESC, customer_id;

-- 2. Accounts Receivable Exposure by Segment

SELECT
    segment,

    COUNT(DISTINCT customer_id) AS customer_count,

    COUNT(*) AS outstanding_invoices,

    SUM(outstanding_balance) AS total_ar,

    SUM(
        CASE
            WHEN days_past_due > 0
            THEN outstanding_balance
            ELSE 0
        END
    ) AS overdue_ar,

    SUM(
        CASE
            WHEN days_past_due > 90
            THEN outstanding_balance
            ELSE 0
        END
    ) AS overdue_90_plus,

    CAST(
        100.0 * SUM(outstanding_balance)
        / NULLIF(
            SUM(SUM(outstanding_balance)) OVER (),
            0
        )
        AS DECIMAL(10,2)
    ) AS percentage_of_total_ar

FROM dbo.vw_ar_aging

WHERE outstanding_balance > 0

GROUP BY segment

ORDER BY total_ar DESC;