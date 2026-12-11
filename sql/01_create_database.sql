CREATE DATABASE NovaTech_AR;
GO

USE NovaTech_AR;
GO
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(150) NOT NULL,
    industry VARCHAR(80) NOT NULL,
    segment VARCHAR(20) NOT NULL,
    country VARCHAR(60) NOT NULL,
    payment_terms INT NOT NULL,
    credit_limit DECIMAL(14,2) NOT NULL,
    customer_since DATE NOT NULL,
    customer_status VARCHAR(20) DEFAULT 'Active',

    CONSTRAINT CK_customer_segment
        CHECK (segment IN ('SMB', 'Mid-Market', 'Enterprise')),

    CONSTRAINT CK_payment_terms
        CHECK (payment_terms IN (15, 30, 45, 60, 90)),

    CONSTRAINT CK_credit_limit
        CHECK (credit_limit >= 0),

    CONSTRAINT CK_customer_status
        CHECK (customer_status IN ('Active', 'Inactive', 'Suspended'))
);
GO
CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY,
    invoice_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    invoice_date DATE NOT NULL,
    due_date DATE NOT NULL,
    invoice_amount DECIMAL(14,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    billing_frequency VARCHAR(20) NOT NULL,

    CONSTRAINT FK_invoice_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    CONSTRAINT CK_invoice_amount
        CHECK (invoice_amount > 0),

    CONSTRAINT CK_invoice_dates
        CHECK (due_date >= invoice_date),

    CONSTRAINT CK_invoice_currency
        CHECK (currency = 'USD'),

    CONSTRAINT CK_billing_frequency
        CHECK (billing_frequency IN (
            'Monthly', 'Quarterly', 'Annual', 'One-Time'
        ))
);
GO
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    invoice_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(14,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    payment_reference VARCHAR(100) NOT NULL,

    CONSTRAINT FK_payment_invoice
        FOREIGN KEY (invoice_id)
        REFERENCES invoices(invoice_id),

    CONSTRAINT CK_payment_amount
        CHECK (payment_amount > 0),

    CONSTRAINT CK_payment_method
        CHECK (payment_method IN (
            'ACH', 
            'Wire Transfer', 
            'Credit Card', 
            'Check'
        ))
);
GO
CREATE TABLE credit_memos (
    credit_memo_id INT PRIMARY KEY,
    credit_memo_number VARCHAR(30) NOT NULL UNIQUE,
    invoice_id INT NOT NULL,
    credit_memo_date DATE NOT NULL,
    credit_memo_amount DECIMAL(14,2) NOT NULL,
    credit_reason VARCHAR(50) NOT NULL,

    CONSTRAINT FK_credit_memo_invoice
        FOREIGN KEY (invoice_id)
        REFERENCES invoices(invoice_id),

    CONSTRAINT CK_credit_memo_amount
        CHECK (credit_memo_amount > 0),

    CONSTRAINT CK_credit_reason
        CHECK (credit_reason IN (
            'Billing Error',
            'Pricing Adjustment',
            'Service Credit',
            'Contract Cancellation',
            'Duplicate Invoice',
            'Goodwill Credit',
            'Usage Adjustment'
        ))
);
GO
CREATE TABLE collections (
    collection_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    contact_date DATE NOT NULL,
    contact_method VARCHAR(20) NOT NULL,
    collection_status VARCHAR(30) NOT NULL,
    promised_amount DECIMAL(14,2) NULL,
    promised_payment_date DATE NULL,
    next_follow_up_date DATE NULL,
    assigned_analyst VARCHAR(100) NOT NULL,
    notes VARCHAR(500) NULL,

    CONSTRAINT FK_collection_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    CONSTRAINT CK_contact_method
        CHECK (contact_method IN (
            'Email',
            'Phone',
            'Meeting',
            'Portal'
        )),

    CONSTRAINT CK_collection_status
        CHECK (collection_status IN (
            'No Response',
            'Promise to Pay',
            'Payment Received',
            'Dispute',
            'Pending Suspension',
            'Escalated',
            'Payment Plan',
            'Reminder Sent'
        )),

    CONSTRAINT CK_promised_amount
        CHECK (promised_amount > 0),

    CONSTRAINT CK_promised_payment_date
        CHECK (promised_payment_date >= contact_date),

    CONSTRAINT CK_next_follow_up_date
        CHECK (next_follow_up_date >= contact_date),

    CONSTRAINT CK_promise_to_pay
        CHECK (
            collection_status <> 'Promise to Pay'
            OR (
                promised_amount IS NOT NULL
                AND promised_payment_date IS NOT NULL
            )
        )
);
GO