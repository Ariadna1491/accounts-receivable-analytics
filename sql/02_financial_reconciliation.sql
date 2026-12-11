USE NovaTech_AR;
GO

-- Financial reconciliation

SELECT
    i.total_billed,
    p.total_collected,
    c.total_credits,

    i.total_billed
    - p.total_collected
    - c.total_credits AS outstanding_balance

FROM
    (
        SELECT SUM(invoice_amount) AS total_billed
        FROM dbo.invoices
    ) AS i

CROSS JOIN
    (
        SELECT SUM(payment_amount) AS total_collected
        FROM dbo.payments
    ) AS p

CROSS JOIN
    (
        SELECT SUM(credit_memo_amount) AS total_credits
        FROM dbo.credit_memos
    ) AS c;

    -- Invoice-level reconciliation

WITH payment_summary AS (

    SELECT
        invoice_id,
        SUM(payment_amount) AS total_paid
    FROM dbo.payments
    GROUP BY invoice_id

),

credit_summary AS (

    SELECT
        invoice_id,
        SUM(credit_memo_amount) AS total_credits
    FROM dbo.credit_memos
    GROUP BY invoice_id

)

SELECT
    i.invoice_id,
    i.invoice_number,
    i.customer_id,
    i.invoice_date,
    i.due_date,
    i.invoice_amount,

    COALESCE(p.total_paid, 0) AS total_paid,
    COALESCE(c.total_credits, 0) AS total_credits,

    i.invoice_amount
    - COALESCE(p.total_paid, 0)
    - COALESCE(c.total_credits, 0)
        AS outstanding_balance

FROM dbo.invoices AS i

LEFT JOIN payment_summary AS p
    ON i.invoice_id = p.invoice_id

LEFT JOIN credit_summary AS c
    ON i.invoice_id = c.invoice_id

ORDER BY outstanding_balance DESC;