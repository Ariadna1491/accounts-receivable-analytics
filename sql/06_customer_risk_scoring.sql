USE NovaTech_AR;
GO

CREATE OR ALTER VIEW dbo.vw_customer_risk AS

WITH customer_balances AS (

    SELECT
        c.customer_id,
        c.customer_name,
        c.segment,
        c.industry,
        c.credit_limit,

        CAST(
            SUM(COALESCE(a.outstanding_balance, 0))
            AS DECIMAL(19,2)
        ) AS total_ar,

        CAST(SUM(
            CASE
                WHEN a.days_past_due > 0
                THEN a.outstanding_balance
                ELSE 0
            END
        ) AS DECIMAL(19,2)) AS overdue_ar,

        CAST(SUM(
            CASE
                WHEN a.days_past_due > 90
                THEN a.outstanding_balance
                ELSE 0
            END
        ) AS DECIMAL(19,2)) AS overdue_90_plus

    FROM dbo.customers AS c

    LEFT JOIN dbo.vw_ar_aging AS a
        ON c.customer_id = a.customer_id
        AND a.outstanding_balance > 0

    GROUP BY
        c.customer_id,
        c.customer_name,
        c.segment,
        c.industry,
        c.credit_limit
),

risk_metrics AS (

    SELECT
        *,

        COALESCE(
            overdue_ar / NULLIF(total_ar, 0),
            0
        ) AS overdue_ratio,

        COALESCE(
            overdue_90_plus / NULLIF(total_ar, 0),
            0
        ) AS overdue_90_ratio,

        total_ar / NULLIF(credit_limit, 0)
            AS credit_utilization

    FROM customer_balances
),

risk_scores AS (

    SELECT
        *,

        CASE
            WHEN overdue_ratio >= 0.75 THEN 40
            WHEN overdue_ratio >= 0.50 THEN 25
            WHEN overdue_ratio >= 0.25 THEN 10
            ELSE 0
        END

        +

        CASE
            WHEN overdue_90_ratio >= 0.50 THEN 40
            WHEN overdue_90_ratio >= 0.25 THEN 25
            WHEN overdue_90_ratio > 0 THEN 10
            ELSE 0
        END

        +

        CASE
            WHEN credit_limit = 0
                AND total_ar > 0 THEN 20
            WHEN credit_utilization >= 1.00 THEN 20
            WHEN credit_utilization >= 0.75 THEN 10
            WHEN credit_utilization >= 0.50 THEN 5
            ELSE 0
        END AS risk_score

    FROM risk_metrics
)

SELECT
    *,

    CASE
        WHEN risk_score >= 75 THEN 'Critical Risk'
        WHEN risk_score >= 50 THEN 'High Risk'
        WHEN risk_score >= 25 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_category

FROM risk_scores;
GO