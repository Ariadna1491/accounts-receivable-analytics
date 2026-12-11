import pandas as pd
import numpy as np
from pathlib import Path

# Random number generator
rng = np.random.default_rng(42)

# Project configuration
NUM_CUSTOMERS = 300
NUM_INVOICES = 5000

START_DATE = pd.Timestamp("2025-01-01")
END_DATE = pd.Timestamp("2026-12-31")

# Data directory
BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"

DATA_DIR.mkdir(exist_ok=True)


def generate_customers():

    # Customer segmentation
    segments = rng.choice(
        ["SMB", "Mid-Market", "Enterprise"],
        size=NUM_CUSTOMERS,
        p=[0.60, 0.30, 0.10]
    )

    # Customer industries
    industries = rng.choice(
        [
            "Technology",
            "Healthcare",
            "Finance",
            "Retail",
            "Manufacturing",
            "Education",
            "Professional Services"
        ],
        size=NUM_CUSTOMERS
    )

    # Customer countries
    countries = rng.choice(
        ["United States", "Canada", "United Kingdom", "Australia"],
        size=NUM_CUSTOMERS,
        p=[0.70, 0.15, 0.10, 0.05]
    )

    # Customer status
    statuses = rng.choice(
        ["Active", "Inactive", "Suspended"],
        size=NUM_CUSTOMERS,
        p=[0.85, 0.10, 0.05]
    )

    # Payment terms and credit limits
    payment_terms = []
    credit_limits = []

    for segment in segments:

        if segment == "SMB":
            payment_terms.append(rng.choice([15, 30]))
            credit_limits.append(rng.integers(5000, 25001))

        elif segment == "Mid-Market":
            payment_terms.append(rng.choice([30, 45, 60]))
            credit_limits.append(rng.integers(25000, 100001))

        else:
            payment_terms.append(rng.choice([45, 60, 90]))
            credit_limits.append(rng.integers(100000, 500001))

    # Customer registration dates
    customer_dates = (
        pd.Timestamp("2020-01-01")
        + pd.to_timedelta(
            rng.integers(0, 1827, size=NUM_CUSTOMERS),
            unit="D"
        )
    )

    # Create customer DataFrame
    customers = pd.DataFrame({
        "customer_id": np.arange(1, NUM_CUSTOMERS + 1),
        "customer_name": [
            f"Company {i:04d}"
            for i in range(1, NUM_CUSTOMERS + 1)
        ],
        "industry": industries,
        "segment": segments,
        "country": countries,
        "payment_terms": payment_terms,
        "credit_limit": credit_limits,
        "customer_since": customer_dates,
        "customer_status": statuses
    })

    return customers

def generate_invoices(customers):

    invoice_records = []

    for i in range(1, NUM_INVOICES + 1):

        # Select an existing customer
        customer = customers.iloc[
            rng.integers(0, len(customers))
        ]

        # Determine invoice amount by customer segment
        if customer["segment"] == "SMB":
            monthly_amount = rng.uniform(100, 1000)

        elif customer["segment"] == "Mid-Market":
            monthly_amount = rng.uniform(1000, 5000)

        else:
            monthly_amount = rng.uniform(5000, 25000)

        # Billing frequency
        frequency = rng.choice(
            ["Monthly", "Quarterly", "Annual", "One-Time"],
            p=[0.70, 0.10, 0.15, 0.05]
        )

        multipliers = {
            "Monthly": 1,
            "Quarterly": 3,
            "Annual": 12,
            "One-Time": 1
        }

        invoice_amount = round(
            monthly_amount * multipliers[frequency], 2
        )

        # Generate invoice date
        earliest_date = max(
            START_DATE,
            customer["customer_since"]
        )

        invoice_date = earliest_date + pd.Timedelta(
            days=int(rng.integers(
                0,
                (END_DATE - earliest_date).days + 1
            ))
        )

        # Calculate due date
        due_date = invoice_date + pd.Timedelta(
            days=int(customer["payment_terms"])
        )

        # Create invoice record
        invoice_records.append({
            "invoice_id": i,
            "invoice_number": f"INV-{i:06d}",
            "customer_id": customer["customer_id"],
            "invoice_date": invoice_date,
            "due_date": due_date,
            "invoice_amount": invoice_amount,
            "currency": "USD",
            "billing_frequency": frequency
        })

    invoices = pd.DataFrame(invoice_records)

    return invoices

def generate_payments(invoices):

    payment_records = []
    payment_id = 1

    for _, invoice in invoices.iterrows():

        # Select payment behavior
        behavior = rng.choice(
            [
                "Early Payment",
                "On Time",
                "Late Payment",
                "Partial Payment",
                "Unpaid"
            ],
            p=[0.10, 0.45, 0.25, 0.12, 0.08]
        )

        invoice_amount = invoice["invoice_amount"]
        invoice_date = invoice["invoice_date"]
        due_date = invoice["due_date"]

        # Unpaid invoices
        if behavior == "Unpaid":
            continue

        # Early payments
        elif behavior == "Early Payment":

            payment_date = max(
                invoice_date,
                due_date - pd.Timedelta(
                    days=int(rng.integers(1, 15))
                )
            )

            payment_amount = invoice_amount

        # On-time payments
        elif behavior == "On Time":

            payment_date = due_date
            payment_amount = invoice_amount

        # Late payments
        elif behavior == "Late Payment":

            payment_date = due_date + pd.Timedelta(
                days=int(rng.integers(1, 121))
            )

            payment_amount = invoice_amount

        # Partial payments
        else:

            payment_date = due_date + pd.Timedelta(
                days=int(rng.integers(0, 61))
            )

            payment_amount = round(
                invoice_amount * rng.uniform(0.20, 0.80),
                2
            )

        # Exclude payments after the reporting date
        if payment_date > END_DATE:
            continue

        # Select payment method
        payment_method = rng.choice(
            ["ACH", "Wire Transfer", "Credit Card", "Check"],
            p=[0.50, 0.25, 0.20, 0.05]
        )

        # Create payment record
        payment_records.append({
            "payment_id": payment_id,
            "invoice_id": invoice["invoice_id"],
            "payment_date": payment_date,
            "payment_amount": payment_amount,
            "payment_method": payment_method,
            "payment_reference": f"PAY-{payment_id:06d}"
        })

        payment_id += 1

    return pd.DataFrame(payment_records)

def generate_credit_memos(invoices, payments):

    credit_records = []
    credit_memo_id = 1

    # Calculate total payments by invoice
    paid_by_invoice = (
        payments.groupby("invoice_id")["payment_amount"].sum()
    )

    for _, invoice in invoices.iterrows():

        # Calculate available outstanding balance
        total_paid = paid_by_invoice.get(
            invoice["invoice_id"], 0
        )

        outstanding = round(
            invoice["invoice_amount"] - total_paid, 2
        )

        # Skip invoices without outstanding balance
        if outstanding <= 0:
            continue

        # Probability of receiving a credit memo
        if rng.random() >= 0.12:
            continue

        # Select credit memo reason
        reason = rng.choice(
            [
                "Billing Error",
                "Pricing Adjustment",
                "Usage Adjustment",
                "Service Credit",
                "Contract Cancellation",
                "Goodwill Credit",
                "Duplicate Invoice"
            ],
            p=[0.30, 0.20, 0.15, 0.15, 0.10, 0.05, 0.05]
        )

        # Avoid classifying paid invoices as duplicates
        if reason == "Duplicate Invoice" and total_paid > 0:
            reason = "Billing Error"

        # Calculate credit memo amount
        if reason == "Duplicate Invoice":

            credit_amount = outstanding

        else:

            credit_amount = round(
                outstanding * rng.uniform(0.10, 0.50),
                2
            )

        if credit_amount <= 0:
            continue

        # Generate credit memo date
        credit_date = invoice["invoice_date"] + pd.Timedelta(
            days=int(rng.integers(1, 61))
        )

        if credit_date > END_DATE:
            continue

        # Create credit memo record
        credit_records.append({
            "credit_memo_id": credit_memo_id,
            "credit_memo_number": f"CM-{credit_memo_id:06d}",
            "invoice_id": invoice["invoice_id"],
            "credit_memo_date": credit_date,
            "credit_memo_amount": credit_amount,
            "credit_reason": reason
        })

        credit_memo_id += 1

    return pd.DataFrame(credit_records)

def generate_collections(invoices, payments, credit_memos):

    collection_records = []
    collection_id = 1

    # Calculate payments and credits by invoice
    paid_by_invoice = (
        payments.groupby("invoice_id")["payment_amount"].sum()
    )

    credits_by_invoice = (
        credit_memos.groupby("invoice_id")["credit_memo_amount"].sum()
    )

    # Create a temporary copy of invoices
    ar = invoices.copy()

    # Calculate outstanding balances
    ar["total_paid"] = (
        ar["invoice_id"].map(paid_by_invoice).fillna(0)
    )

    ar["total_credits"] = (
        ar["invoice_id"].map(credits_by_invoice).fillna(0)
    )

    ar["outstanding_balance"] = (
        ar["invoice_amount"]
        - ar["total_paid"]
        - ar["total_credits"]
    ).round(2)

    # Identify overdue invoices
    overdue = ar[
        (ar["outstanding_balance"] > 0)
        & (ar["due_date"] < END_DATE)
    ]

    # Calculate overdue balance by customer
    overdue_by_customer = (
        overdue.groupby("customer_id")
        ["outstanding_balance"].sum()
    )

    # Generate collection activities
    for customer_id, balance in overdue_by_customer.items():

        num_activities = rng.integers(1, 5)

        for _ in range(num_activities):

            status = rng.choice(
                [
                    "Reminder Sent",
                    "No Response",
                    "Promise to Pay",
                    "Dispute",
                    "Payment Plan",
                    "Pending Suspension",
                    "Escalated"
                ],
                p=[0.25, 0.25, 0.20, 0.10, 0.10, 0.05, 0.05]
            )

            contact_date = END_DATE

            contact_method = rng.choice(
                ["Email", "Phone", "Meeting", "Portal"],
                p=[0.65, 0.20, 0.10, 0.05]
            )

            promised_amount = None
            promised_payment_date = None

            # Generate payment promises
            if status in ["Promise to Pay", "Payment Plan"]:

                promised_amount = round(
                    min(balance, max(0.01,
                        balance * rng.uniform(0.25, 1.00)
                    )), 2
                )

                promised_payment_date = contact_date + pd.Timedelta(
                    days=int(rng.integers(3, 31))
                )

            # Schedule next follow-up
            next_follow_up_date = contact_date + pd.Timedelta(
                days=int(rng.integers(3, 15))
            )

            assigned_analyst = rng.choice(
                [
                    "Analyst A",
                    "Analyst B",
                    "Analyst C",
                    "Analyst D"
                ]
            )

            collection_records.append({
                "collection_id": collection_id,
                "customer_id": customer_id,
                "contact_date": contact_date,
                "contact_method": contact_method,
                "collection_status": status,
                "promised_amount": promised_amount,
                "promised_payment_date": promised_payment_date,
                "next_follow_up_date": next_follow_up_date,
                "assigned_analyst": assigned_analyst,
                "notes": f"Collection activity: {status}"
            })

            collection_id += 1

    return pd.DataFrame(collection_records)

if __name__ == "__main__":

    # Generate datasets
    customers = generate_customers()
    invoices = generate_invoices(customers)
    payments = generate_payments(invoices)
    credit_memos = generate_credit_memos(invoices, payments)

    collections = generate_collections(
        invoices,
        payments,
        credit_memos
    )

    # Export datasets
    datasets = {
        "customers": customers,
        "invoices": invoices,
        "payments": payments,
        "credit_memos": credit_memos,
        "collections": collections
    }

    for name, dataframe in datasets.items():

        dataframe.to_csv(
            DATA_DIR / f"{name}.csv",
            index=False,
            date_format="%Y-%m-%d"
        )

        print(f"\n{name.upper()}")
        print(dataframe.head())
        print("Dataset shape:", dataframe.shape)

    # Financial summary
    total_billed = invoices["invoice_amount"].sum()
    total_collected = payments["payment_amount"].sum()
    total_credits = credit_memos["credit_memo_amount"].sum()

    outstanding_balance = (
        total_billed - total_collected - total_credits
    )

    print("\nFINANCIAL SUMMARY")
    print(f"Total billed: ${total_billed:,.2f}")
    print(f"Total collected: ${total_collected:,.2f}")
    print(f"Total credits: ${total_credits:,.2f}")
    print(f"Outstanding balance: ${outstanding_balance:,.2f}")

    print("\nCOLLECTION SUMMARY")
    print(f"Total activities: {len(collections)}")
    print(collections["collection_status"].value_counts())

    print("\nAll datasets generated successfully!")