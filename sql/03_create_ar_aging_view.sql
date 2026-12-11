USE NovaTech_AR;
GO

CREATE OR ALTER VIEW dbo.vw_ar_aging AS

WITH payment_summary AS (
    SELECT
        invoice_id,
        CAST(SUM(payment_amount) AS DECIMAL(19,2)) AS total_paid
    FROM dbo.payments
    WHERE payment_date <= '20261231'
    GROUP BY invoice_id
),

credit_summary AS (
    SELECT
        invoice_id,
        CAST(SUM(credit_memo_amount) AS DECIMAL(19,2)) AS total_credits
    FROM dbo.credit_memos
    WHERE credit_memo_date <= '20261231'
    GROUP BY invoice_id
),

invoice_balances AS (
    SELECT
        i.invoice_id,
        i.invoice_number,
        i.customer_id,
        c.customer_name,
        c.segment,
        c.industry,
        c.country,
        i.invoice_date,
        i.due_date,
        i.invoice_amount,
        COALESCE(p.total_paid, 0) AS total_paid,
        COALESCE(cm.total_credits, 0) AS total_credits,

        i.invoice_amount
            - COALESCE(p.total_paid, 0)
            - COALESCE(cm.total_credits, 0)
            AS outstanding_balance,

        DATEDIFF(
            DAY,
            i.due_date,
            '20261231'
        ) AS days_past_due

    FROM dbo.invoices AS i

    INNER JOIN dbo.customers AS c
        ON i.customer_id = c.customer_id

    LEFT JOIN payment_summary AS p
        ON i.invoice_id = p.invoice_id

    LEFT JOIN credit_summary AS cm
        ON i.invoice_id = cm.invoice_id

    WHERE i.invoice_date <= '20261231'
)

SELECT
    *,

    CASE
        WHEN outstanding_balance = 0 THEN 'Settled'
        WHEN days_past_due <= 0 THEN 'Current'
        WHEN days_past_due <= 30 THEN '1-30 Days'
        WHEN days_past_due <= 60 THEN '31-60 Days'
        WHEN days_past_due <= 90 THEN '61-90 Days'
        ELSE '90+ Days'
    END AS aging_bucket,

    CASE
        WHEN outstanding_balance = 0 THEN 'Settled'
        WHEN days_past_due > 0 THEN 'Overdue'
        ELSE 'Not Due'
    END AS ar_status

FROM invoice_balances;
GO