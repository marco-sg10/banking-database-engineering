# SQL Queries Documentation

## Query 1: High-Value Customers

### Original Query
File: `query1_original.sql`

### Business Objective
Identify the 100 customers with highest transaction volume in the last 30 days who have made more than 5 transactions in that period. In the current competitive banking environment, retaining high-value customers is fundamental for business sustainability. Customers with high transaction volume represent an important source of commission income and are ideal candidates for premium financial products.

### Input Data
- Cliente table (customer information)
- Cuenta table (account information)
- Transaccion table (transaction records with dates and amounts)

### Expected Output
- customer_id
- DNI
- Full name
- Email
- Total number of transactions (> 5)
- Total transaction amount
- Top 100 ordered by total amount descending

### Operations
- JOIN: Cliente ↔ Cuenta ↔ Transaccion
- Filter: Transactions in last 30 days
- Aggregation: COUNT, SUM
- HAVING: More than 5 transactions
- ORDER BY: Total amount descending
- LIMIT: 100

### Performance Bottlenecks
- Sequential Scan on Transaccion for date filtering
- Hash Join between Cuenta and Transaccion (memory intensive)
- Hash Join between Cliente and previous result
- External Sort by total amount
- Aggregations calculated after processing all rows

### Issues
None identified. Query is correct as per original design.

---

## Query 2: Loan Analysis

### Original Query
File: `query2_original.sql`

### Business Objective
List active loans that haven't expired yet, showing the associated client, original amount, current balance, days remaining until completion, and a risk level calculated based on the percentage of outstanding debt. Credit risk management is fundamental for the financial health of the bank, so the risk area executes this query daily to identify credit risk levels.

### Input Data
- Prestamo table (loan information)
- Cliente table (customer information)

### Expected Output
- loan_id
- Customer name
- Original amount
- Current balance
- Days remaining
- Risk level (ALTO/MEDIO/BAJO based on debt percentage)

### Operations
- JOIN: Prestamo ↔ Cliente
- Filter: Loans with fecha_fin >= current date
- CASE: Risk classification based on saldo_actual vs monto
- No explicit filter for loan status (estado)

### Performance Bottlenecks
- Sequential Scan on Prestamo to evaluate date limit
- Linear access for each customer without index

### Issues Identified
1. **Missing active loan filter**: The query does not filter by loan status (estado). According to business rules, it should probably filter for active loans (estado = 'vigente') to exclude cancelled or paid loans.
2. **Risk classification logic**: The risk thresholds (80% and 50%) are arbitrary demonstration rules, not validated financial models.

---

## Query 3: Default Risk Assessment

### Original Query
File: `query3_original.sql`

### Business Objective
Get the 100 loans with highest default risk, showing for each customer the loan amount, current balance, days elapsed since start, and a risk classification based on the proportion of outstanding debt. In the banking sector, credit risk management is one of the most critical activities, as payment defaults directly affect liquidity, profitability, and regulatory solvency indicators.

### Input Data
- Prestamo table (loan information)
- Cliente table (customer information)

### Expected Output
- customer_id
- Customer name
- Loan amount
- Current balance
- Days elapsed
- Risk classification (RIESGO ALTO/MEDIO/BAJO)

### Operations
- JOIN: Prestamo ↔ Cliente
- CASE: Risk classification based on saldo_actual vs monto
- ORDER BY: Risk level descending
- LIMIT: 100

### Performance Bottlenecks
- Sequential Scan on Transaccion with BETWEEN date filter
- Multiple LEFT JOINs with subclass tables
- Each LEFT JOIN without index requires full Sequential Scan
- External Sort by date and amount

### Issues Identified
1. **Text-based sorting**: ORDER BY riesgo_mora DESC uses alphabetical sorting, which is incorrect:
   - Alphabetically: "RIESGO BAJO" > "RIESGO MEDIO" > "RIESGO ALTO"
   - Semantically: "RIESGO ALTO" > "RIESGO MEDIO" > "RIESGO BAJO"
   - This causes incorrect ordering of results
2. **Risk classification logic**: The risk thresholds (70% and 40%) are arbitrary demonstration rules, not validated financial models.

---

## Query 4: Consolidated Customer Financial Dashboard

### Original Query
File: `query4_original.sql`

### Business Objective
Show the consolidated financial position of each customer. List each customer in the bank. Count how many accounts and loans they have. Get total balance in all accounts and total debt in loans. Calculate how many transactions they made in the last 30 days. Classify their financial activity level based on that number (VERY HIGH, HIGH, MEDIUM). Order results by total balance and show a maximum of 500 customers. This classification allows the bank to segment its customer base and offer personalized products.

### Input Data
- Cliente table
- Cuenta table
- Prestamo table
- Transaccion table

### Expected Output
- customer_id
- DNI
- Full name
- Total accounts
- Total balance
- Total loans
- Total debt
- Transactions in last 30 days
- Activity level (MUY_ALTO/ALTO/MEDIO)
- Top 500 ordered by total balance descending

### Operations
- LEFT JOIN: Cliente ↔ Cuenta
- LEFT JOIN: Cliente ↔ Prestamo
- 3 Correlated subqueries for transaction count
- Aggregation: COUNT(DISTINCT), SUM, COALESCE
- CASE: Activity classification
- HAVING: At least one account
- ORDER BY: Total balance descending
- LIMIT: 500

### Performance Bottlenecks
- Multiple costly correlated subqueries
- First subquery: Sequential Scan on Transaccion with temporal filter
- Subquery executed 3 times in CASE statement
- Without indexes, each subquery processes entire Transaccion table
- Very high cumulative complexity due to repeated accesses

### Issues Identified
1. **Duplicate sum risk**: When joining multiple 1:N relationships (Cuenta and Prestamo both 1:N to Cliente), the aggregation SUM(cu.saldo) and SUM(p.saldo_actual) could potentially duplicate values if the joins create a Cartesian product. However, COUNT(DISTINCT) mitigates this for counts, but SUM without DISTINCT could still be affected.
2. **Repeated subqueries**: The transaction count subquery is executed 3 times (once for display, twice in CASE). This is highly inefficient.
3. **Risk classification logic**: The activity thresholds (50 and 20 transactions) are arbitrary demonstration rules.
