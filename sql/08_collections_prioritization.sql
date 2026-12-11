USE NovaTech_AR;
GO

CREATE OR ALTER VIEW dbo.vw_collections_priority AS

WITH ranked_contacts AS (

    SELECT
        collection_id,
        customer_id,
        contact_date,
        contact_method,
        collection_status,
        promised_amount,
        promised_payment_date,
        next_follow_up_date,
        assigned_analyst,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY contact_date DESC,
                     collection_id DESC
        ) AS rn

    FROM dbo.collections

    WHERE contact_date <= '20261231'
),

latest_contact AS (

    SELECT *
    FROM ranked_contacts
    WHERE rn = 1

),

customer_worklist AS (

    SELECT
        r.customer_id,
        r.customer_name,
        r.segment,
        r.industry,
        r.total_ar,
        r.overdue_ar,
        r.overdue_90_plus,
        r.risk_score,
        r.risk_category,

        lc.contact_date AS last_contact_date,
        lc.contact_method,

        COALESCE(
            lc.collection_status,
            'Not Contacted'
        ) AS collection_status,

        lc.promised_amount,
        lc.promised_payment_date,
        lc.next_follow_up_date,

        COALESCE(
            lc.assigned_analyst,
            'Unassigned'
        ) AS assigned_analyst

    FROM dbo.vw_customer_risk AS r

    LEFT JOIN latest_contact AS lc
        ON r.customer_id = lc.customer_id

    WHERE r.overdue_ar > 0
)

SELECT
    *,

    CASE
        WHEN risk_category = 'Critical Risk'
            AND collection_status IN (
                'No Response',
                'Not Contacted',
                'Pending Suspension'
            )
        THEN 'P1 - Immediate Action'

        WHEN risk_category IN (
            'Critical Risk',
            'High Risk'
        )
            OR collection_status = 'Escalated'
        THEN 'P2 - High Priority'

        WHEN collection_status IN (
            'Promise to Pay',
            'Dispute',
            'Payment Plan'
        )
        THEN 'P3 - Follow-up Required'

        ELSE 'P4 - Standard Monitoring'

    END AS collection_priority

FROM customer_worklist;
GO