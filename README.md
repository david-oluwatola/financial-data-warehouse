# Financial Transaction Data Warehouse – SQL Schema Design

## Overview

This project is a **SQL-based data warehouse schema design** created as part of my personal data engineering portfolio.

The project demonstrates how a transactional financial dataset can be structured into a **dimensional data warehouse using a Star Schema**. It focuses primarily on database and data warehouse design concepts, including:

- Star schema design
- Fact and dimension tables
- Surrogate keys
- Slowly Changing Dimensions (SCD Type 2)
- Primary and foreign key relationships
- Transaction-level fact modeling
- Sample data generation
- Referential integrity
- Dimensional modeling best practices

The project does **not** represent a production financial system. The data is synthetic and is included purely to demonstrate the schema and data warehouse design.

---

## Project Objectives

The main objectives of this project are to demonstrate my understanding of:

1. Designing a dimensional data warehouse from a financial transaction perspective.
2. Separating **facts** from descriptive **dimensions**.
3. Implementing a **Star Schema** using SQL.
4. Implementing the structure required for **Slowly Changing Dimensions (SCD Type 2)**.
5. Establishing relationships between fact and dimension tables using foreign keys.
6. Generating realistic sample data for testing the warehouse schema.

---

## Data Warehouse Architecture

The warehouse follows a **Star Schema** design.

The central fact table is:

- `fact_transaction`

It is surrounded by dimension tables that provide descriptive context for each transaction.

<img src="schema-diagram/financial-data-warehouse-schema.png" alt="Schema Design Diagram" width="3000" />

The `fact_transaction` table contains the transactional measures and foreign keys to the surrounding dimensions.

---

## Tables

### Fact Table

#### `fact_transaction`

The central fact table stores individual financial transactions.

Key attributes include:

- `transaction_key`
- `transaction_id`
- `date_key`
- `merchant_key`
- `transaction_status_key`
- `sender_bank_key`
- `receiver_bank_key`
- `customer_key`
- `sender_account_key`
- `receiver_account_key`
- `transaction_currency_key`
- `payment_method_key`
- `transaction_type_key`
- `transaction_amount`
- `transaction_fee`
- `net_transaction_amount`
- `original_transaction_key`
- `is_reversal`

The intended grain of this table is:

> **One row represents one financial transaction.**

---

## Dimension Tables

### `dim_date`

Provides temporal attributes for transactions, including:

- Date
- Year
- Month
- Day
- Day name
- Month name
- Quarter
- Weekend indicator
- Month/quarter/year boundary indicators

This allows transactions to be analyzed across different time dimensions.

---

### `dim_customer`

Contains descriptive information about customers, including:

- Customer name
- Email
- Phone
- Address
- Effective date
- End date
- Active status

---

### `dim_account`

Contains customer account information, including:

- Account number
- Account type
- Account status
- Customer
- Effective date
- End date
- Active status

The account dimension is linked to `dim_customer`.

---

### `dim_merchant`

Contains merchant-related information such as:

- Merchant name
- Merchant category
- Location
- Contact information
- Effective date
- End date
- Active status

---

### `dim_bank`

Contains information about participating banks.

Attributes include:

- Bank name
- Location
- Email
- Phone
- Effective date
- End date
- Active status

The transaction fact table supports both **sender and receiver banks**.

---

### `dim_currency`

Contains supported currencies and their descriptive information.

Example currencies include:

- NGN
- USD
- GBP
- EUR

---

### `dim_payment_method`

Defines how a transaction was initiated or processed.

Examples include:

- Bank Transfer
- Debit Card
- Credit Card
- USSD
- Mobile App
- Internet Banking
- Cash
- Direct Debit

---

### `dim_transaction_type`

Defines the type of financial transaction.

Examples include:

- Transfer
- Payment
- Purchase
- Deposit
- Withdrawal
- Refund
- Fee
- Bill Payment

---

### `dim_transaction_status`

Defines the current status of a transaction.

Examples include:

- Completed
- Pending
- Failed
- Reversed
- Cancelled

---

## Slowly Changing Dimensions

The project demonstrates the structure required for **Slowly Changing Dimension Type 2 (SCD Type 2)**.

Several dimensions contain:

```text
effective_date
end_date
is_active
```

These attributes allow historical changes to dimensional records to be preserved rather than simply overwriting the previous value.

For example, if a merchant changes category, a new dimensional record can be created while retaining the previous version.

Conceptually:

```text
merchant_key | merchant_name | category    | effective_date | end_date   | is_active
-------------|---------------|-------------|----------------|------------|----------
101          | ABC Store     | Retail      | 2025-01-01     | 2026-05-31 | false
102          | ABC Store     | Supermarket | 2026-06-01     | NULL       | true
```

This allows historical transactions to remain associated with the appropriate version of the dimension.

---

## Surrogate Keys

The warehouse uses surrogate keys for dimensions, such as:

```text
customer_key
account_key
merchant_key
bank_key
currency_key
```

These keys are independent of the business identifiers and are used to establish relationships between fact and dimension tables.

For example:

```text
fact_transaction.customer_key
              |
              v
dim_customer.customer_key
```

This approach supports dimensional modeling and SCD Type 2 implementations.

---

## Sample Data

Synthetic sample data is included to demonstrate that the schema can be populated and queried.

The data is synthetic and does not represent real customers, financial institutions, merchants, or transactions.

---

## Key Data Warehouse Concepts Demonstrated

This project demonstrates the following concepts:

### Star Schema

A central fact table is surrounded by dimension tables to support analytical workloads.

### Fact and Dimension Separation

Measures such as:

```text
transaction_amount
transaction_fee
net_transaction_amount
```

are stored in the fact table, while descriptive attributes are stored in dimensions.

### SCD Type 2

Historical versions of dimension records can be maintained using effective and end dates and an active-record indicator.

### Surrogate Keys

Warehouse-generated keys are used instead of relying exclusively on source-system identifiers.

### Referential Integrity

Foreign key constraints ensure that fact records reference valid dimension records.

### Transaction Grain

The fact table is designed around a clearly defined grain:

> One row per transaction.

## Analytical Business Queries

The project includes analytical SQL queries in [`sql/business_queries.sql`](sql/business_queries.sql). These queries demonstrate how the warehouse can support operational, financial, and performance reporting.

The query set includes:

- Failed transaction percentages by payment method, merchant, and transaction type
- Processed transaction volume, fee revenue, and net volume by merchant
- Highest-performing merchant by successful transaction count
- Most-used payment method by successful transaction count
- Payment method generating the most fee profit
- Reversal rates by sender bank, payment method, and merchant
- Overall transaction status distribution and volume
- Monthly processed volume and fee profit
- Performance by transaction type, including average transaction value
- Bank-to-bank processed volume
- Top customers by processed volume
- Average transaction value by payment method and transaction status

For these reports, payment methods are sourced from `dim_payment_method`, successful transactions are transactions with a `Completed` status.

---

## Technology

- **SQL**
- **PostgreSQL**
- Relational Database Design
- Dimensional Modeling
- Star Schema

---

## Project Structure

A simple repository structure could be:

```text
financial-data-warehouse/
│
├── README.md
│
├── sql/
│   ├── schema.sql
│   ├── sample_data.sql
│   └── business_queries.sql
│
└── schema-diagram/
    └── financial-data-warehouse-schema.png
```

`sql/schema.sql` contains the table definitions and relationships.

`sql/sample_data.sql` contains synthetic data used to populate the warehouse.

[`schema-diagram/financial-data-warehouse-schema.png`](schema-diagram/financial-data-warehouse-schema.png) contains the visual representation of the warehouse architecture.

---

## Future Improvements

Potential future extensions to the project include:

- Implementing an actual SCD Type 2 loading process
- Adding automated data quality checks
- Adding additional dimensions such as transaction channel
- Building dashboards on top of the warehouse
- Implementing an ETL/ELT pipeline to populate the warehouse

---

## Disclaimer

This project is a **portfolio demonstration of SQL and data warehouse schema design**. All sample data is synthetic and is not intended to represent real financial information or real individuals or organizations.
# financial-data-warehouse
