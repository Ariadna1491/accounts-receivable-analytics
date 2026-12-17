# Accounts Receivable Analytics

### End-to-End Financial Data Analytics & Collections Automation

![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?style=for-the-badge)
![Pandas](https://img.shields.io/badge/Pandas-150458?style=for-the-badge&logo=pandas&logoColor=white)
![NumPy](https://img.shields.io/badge/NumPy-013243?style=for-the-badge&logo=numpy&logoColor=white)
![Matplotlib](https://img.shields.io/badge/Matplotlib-31748F?style=for-the-badge)
![Jupyter](https://img.shields.io/badge/Jupyter-F37626?style=for-the-badge&logo=jupyter&logoColor=white)

## Project Overview

An end-to-end financial analytics project designed to
evaluate accounts receivable performance, identify
customer risk exposure and automate collections
prioritization.

The project simulates the financial operations of
NovaTech Solutions, a fictional B2B SaaS company,
using synthetic financial data.

It combines financial domain expertise, relational
database management, data processing, financial
reporting and business intelligence.

**Author:** Ariadna Geremias

**Reporting Date:** December 31, 2026

**Currency:** USD

## Executive Financial Dashboard

![Executive Financial Dashboard](visualizations/executive_financial_dashboard.png)

## Key Financial Results

| Financial KPI | Result |
|---|---:|
| Total Billed | $34,864,033.94 |
| Total Collected | $27,026,699.41 |
| Total Credit Memos | $340,767.52 |
| Outstanding Receivables | $7,496,567.01 |
| Current Receivables | $2,582,539.87 |
| Overdue Receivables | $4,914,027.14 |
| Overdue Rate | 65.55% |
| 90+ Days Past Due | $3,738,913.83 |
| Financial Reconciliation Difference | $0.00 |

## Business Objectives

- Analyze accounts receivable and aging distribution.
- Identify overdue balances and customer concentration.
- Evaluate customer financial risk.
- Automate collections prioritization.
- Analyze collections activities and payment promises.
- Generate actionable business insights.
- Automate financial reporting and reconciliation.

## Business Impact & Operational Efficiency

Which customers should the collections team contact first? The aging report and customer risk scores help analysts prioritize overdue accounts. Automated balance checks let them focus on discrepancies before contacting customers. In the synthetic dataset, SQL and Python agreed on the outstanding balance of $7,496,567.01.

### Illustrative weekly time savings

These are hypothetical staffing assumptions, not measured results. Both workflows start with available source data and end with a reviewed report.

| Task | Manual | Using the project | Time saved |
|---|---:|---:|---:|
| Prepare and review the aging report | 120 min | 10 min | 110 min |
| Reconcile outstanding balances | 90 min | 15 min | 75 min |

Across 52 weekly cycles, 185 minutes per cycle would free up **160 hours and 20 minutes per year** for activities such as resolving disputes and following up on payment promises.

To test this estimate, time both workflows on the same data across several cycles, including refreshes, corrections and review. Compare output accuracy and deduct setup and maintenance time before reporting net savings.

## Dataset Overview

All datasets were generated using Python, Pandas and
NumPy to simulate realistic financial operations.

| Dataset | Records |
|---|---:|
| Customers | 300 |
| Invoices | 5,000 |
| Payments | 4,302 |
| Credit Memos | 132 |
| Collections | 744 |
| **Total Records** | **10,478** |

## Project Architecture

```mermaid
flowchart TD
    A[Synthetic Data Generation - Python and NumPy]
    B[CSV Financial Datasets]
    C[Data Quality and Validation - Pandas]
    D[ETL Pipeline - Python and PyODBC]
    E[SQL Server Relational Database]
    F[Financial Analytics and SQL Views]
    G[Python Financial Analysis]
    H[Matplotlib Visualizations]
    I[Executive Dashboard and Financial Reports]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
    G --> I
    H --> I
```

## Technical Implementation

### SQL Server

- Relational database design.
- Primary and foreign key constraints.
- Data integrity and business rules.
- Common Table Expressions (CTEs).
- INNER JOIN and LEFT JOIN operations.
- Window Functions.
- Financial aggregations.
- Reusable analytical views.
- Customer risk scoring.
- Collections prioritization.

### Python and Pandas

- Synthetic financial data generation.
- Data cleaning and transformation.
- Automated data validation.
- Financial reconciliation.
- SQL Server integration using PyODBC.
- Financial KPI calculation.
- Data aggregation and analysis.
- Automated CSV report generation.

### NumPy

- Random data generation.
- Probability-based customer segmentation.
- Numerical operations.
- Financial consistency validation.

### Matplotlib

- Financial data visualization.
- Horizontal and stacked bar charts.
- Donut charts.
- Executive KPI cards.
- Multi-chart dashboards using GridSpec.

## Financial Analysis

### 1. Accounts Receivable Aging

![AR Aging Distribution](visualizations/ar_aging_distribution.png)

Approximately 65.55% of outstanding receivables
are overdue, while 49.88% of total receivables
are more than 90 days past due.

### 2. Customer Segment Exposure

![Customer Segment Exposure](visualizations/customer_segment_exposure.png)

Enterprise customers account for 57.64% of
total outstanding receivables.

SMB customers have the highest overdue ratio,
representing approximately 84.5% of their
outstanding balances.

### 3. Customer Risk Scoring

![Customer Risk Distribution](visualizations/customer_risk_distribution.png)

A rule-based customer risk scoring model was
developed using:

- Overdue Ratio.
- 90+ Days Past Due Ratio.
- Credit Utilization.

Customers are classified into four risk categories.

| Risk Category | Customers |
|---|---:|
| Critical Risk | 169 |
| High Risk | 78 |
| Medium Risk | 31 |
| Low Risk | 22 |

High and Critical Risk customers represent
approximately $6.07 million in outstanding
receivables.

### 4. Customer Concentration Analysis

![Top 10 Customers](visualizations/top_10_customers.png)

The analysis identifies the largest individual
customer balances and potential financial
concentration risks.

### 5. Collections Prioritization Engine

![Collections Priority](visualizations/collections_priority_distribution.png)

An automated collections prioritization engine
classifies customers based on financial risk,
overdue exposure and collection status.

| Priority | Customers |
|---|---:|
| P1 - Immediate Action | 40 |
| P2 - High Priority | 208 |
| P3 - Follow-up Required | 18 |
| P4 - Standard Monitoring | 28 |

P1 and P2 customers account for approximately
92.05% of total overdue receivables.

### 6. Collections Performance

![Collections Performance](visualizations/collections_performance.png)

| Operational KPI | Result |
|---|---:|
| Collection Activities | 744 |
| Customers Contacted | 294 |
| Collection Analysts | 4 |
| Payment Promises | 154 |
| Promise to Pay Rate | 20.70% |
| Recorded Payment Promises | $1,994,249.06 |

## Data Quality and Financial Validation

The project incorporates automated validation checks
to verify:

- Primary key uniqueness.
- Referential integrity.
- Missing values.
- Duplicate records.
- Financial business rules.
- Date consistency.
- Outstanding balance calculations.
- Financial reconciliation.

Financial results were cross-validated between
SQL Server and Python.

**Financial Reconciliation Difference: $0.00**

## Business Recommendations

1. Prioritize high-value overdue accounts.
2. Strengthen collections strategies for balances
   exceeding 90 days past due.
3. Implement segment-specific collection strategies.
4. Monitor high-risk customers and credit utilization.
5. Improve billing dispute resolution processes.
6. Establish structured payment promise monitoring.
7. Automate recurring financial reporting.

## Project Structure

```text
accounts-receivable-analytics/
│
├── data/
│   └── Synthetic financial datasets
│
├── notebooks/
│   ├── 00_environment_test.ipynb
│   ├── 01_data_quality_validation.ipynb
│   └── 02_financial_analytics.ipynb
│
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_financial_reconciliation.sql
│   ├── 03_create_ar_aging_view.sql
│   ├── 04_ar_aging_analysis.sql
│   ├── 05_customer_risk_analysis.sql
│   ├── 06_customer_risk_scoring.sql
│   ├── 07_collections_performance.sql
│   └── 08_collections_prioritization.sql
│
├── src/
│   ├── generate_data.py
│   └── load_data.py
│
├── visualizations/
│   └── Financial charts and executive dashboard
│
├── reports/
│   └── Financial reports and executive summary
│
├── .gitignore
├── requirements.txt
└── README.md
```

## Getting Started

### Prerequisites

- Python
- SQL Server
- Microsoft ODBC Driver 18 for SQL Server
- Jupyter Notebook or Visual Studio Code

### Setup

1. Clone the repository.
2. Create and activate a Python virtual environment.
3. Install the required dependencies:

```bash
pip install -r requirements.txt
```

4. Execute `sql/01_create_database.sql` in SQL Server.
5. Generate the synthetic financial datasets:

```bash
python src/generate_data.py
```

6. Run `notebooks/01_data_quality_validation.ipynb`.
7. Configure the local SQL Server connection in
   `src/load_data.py`.
8. Load the validated data into a newly created,
   empty database:

```bash
python src/load_data.py
```

9. Execute the SQL scripts from 02 through 08 in order.
10. Configure the database connection in
    `notebooks/02_financial_analytics.ipynb`.
11. Execute the notebook to generate the financial
    analysis, visualizations and reports.

## Executive Report

For a detailed interpretation of the financial
results and strategic recommendations, see:

[Executive Summary](reports/executive_summary.md)

## Analytical Limitations

- All financial data is synthetic.
- NovaTech Solutions is a fictional company.
- Risk classifications are based on business rules,
  not statistically validated default probabilities.
- Recorded payment promises do not represent
  guaranteed future cash inflows.
- Results are based on a fixed simulated reporting date.

## About the Author

**Ariadna Geremias**

Finance professional with over seven years of
experience in Billing, Accounts Receivable,
Collections and Financial Operations.

Currently pursuing a Bachelor's degree in Data
Science at Universidad Nacional Guillermo Brown
(UNaB), combining financial expertise with
data analytics, programming and process automation.

[GitHub Profile](https://github.com/Ariadna1491)

---
Financial Data Analytics Portfolio | Project 01