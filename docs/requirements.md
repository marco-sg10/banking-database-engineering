# Requirements Analysis

## Business Problem

Financial institutions manage a high volume of information related to customers, accounts, loans, and transactions of various types. Proper organization of this data is essential to guarantee operational efficiency, security of operations, and traceability of financial movements. The proposed system aims to represent the operation of a generic bank, capable of registering common operations such as deposits, withdrawals, transfers, loan payments, and disbursements in a structured and centralized manner.

## Current Solution

Currently, many small financial institutions or credit cooperatives manage information manually or through non-integrated electronic spreadsheets, which hinders traceability and generates redundancy and inconsistencies in data. The use of isolated tools prevents a global view of the customer and their transaction history, making informed decision-making difficult.

### Current Data Storage
Data is typically stored in spreadsheets, text documents, or partial systems that do not guarantee referential integrity. Each area (e.g., loans, accounts, or cards) may have its own database or file, without a common structure or automatic validation mechanisms.

### Data Flow
The current information flow typically involves:
1. Manual registration of customers and accounts in spreadsheets
2. Manual updates of movements and balances
3. Manual report generation without cross-validation
4. High probability of errors due to duplication or information loss

## System Requirements

### Information Objects

**Cliente (Customer)**
- Natural person registered in the bank
- Attributes: DNI, name, address, phone, email

**Cuenta (Account)**
- Financial product associated with a customer
- Attributes: account number, type, balance, opening date

**Transacción (Transaction)**
- Operation registered in an account
- Attributes: amount, date, description, type (deposit, withdrawal, transfer, payment, or disbursement)

**Préstamo (Loan)**
- Credit contract associated with a customer
- Information: amount, interest rates, installments, start and end dates

**Tarjeta (Card)**
- Payment method linked to an account and customer
- Attributes: card number, type, issue and expiration dates

### Expected Features

The system must:
- Maintain integrity and consistency in all registration operations
- Allow insertion, update, deletion, and querying of information
- Validate relationships between entities (e.g., an account belongs to a customer)
- Guarantee traceability of performed transactions
- Allow complex queries and analytical reports on financial movements

### User Types

- **System Administrator**: Responsible for initial configuration, maintenance, and database security
- **Financial Analyst**: Responsible for generating queries and reports on transactions, loans, and accounts
- **Customer Service User**: Responsible for registering new operations, account openings, or loan requests

### Query and Update Types

- Queries of customers with active loans or accounts with balance above a certain value
- Queries of transactions by date range or type
- Balance updates after deposit or withdrawal operations
- Insertion of new accounts or cards associated with existing customers

### Estimated Database Size

For a medium-sized financial institution, the database is estimated to handle between 50,000 and 200,000 customers, each with multiple accounts and daily transactions. In testing phases, synthetic data sets with volumes of 1,000, 10,000, 100,000, and 1,000,000 records will be used for performance analysis and optimization.

## Project Objectives

1. Design an efficient and normalized relational database that correctly models the banking domain
2. Ensure data integrity through primary keys, foreign keys, and constraints
3. Facilitate management and analysis of financial information
4. Provide a solid foundation for the development of future digital banking applications

## Potential Issues

- Difficulty generating realistic and coherent synthetic data
- Possible performance problems with large data volumes
- Complexity in defining relationships and integrity constraints

## Project Scope

The system is limited to modeling the data structure and basic operations of the banking domain.
- No graphical interface or web application will be implemented in this stage
- The scope covers creation, manipulation, and querying of data in PostgreSQL
