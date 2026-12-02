# Banking Database Engineering — PostgreSQL & SQL Performance Optimization

A comprehensive database engineering project demonstrating the design, implementation, and optimization of a relational banking database system. This project showcases database modeling, SQL development, query optimization, and performance benchmarking using PostgreSQL.

## Project Overview

This project reconstructs an academic database design into a professional portfolio-worthy implementation. It models a complete banking system with customers, accounts, transactions, loans, and payment cards, demonstrating advanced database engineering concepts including normalization, indexing strategies, and performance analysis.

## Business Problem

Financial institutions manage high volumes of information related to customers, accounts, loans, and transactions. Proper organization of this data is essential for operational efficiency, security of operations, and traceability of financial movements. Many small institutions still manage information manually or through non-integrated systems, leading to data redundancy, inconsistencies, and poor decision-making capabilities.

This project addresses these challenges by implementing a centralized, normalized relational database that ensures data integrity, enables complex analytical queries, and supports scalable operations.

## Project Objectives

- Design an efficient and normalized relational database modeling the banking domain
- Ensure data integrity through primary keys, foreign keys, and constraints
- Facilitate management and analysis of financial information
- Demonstrate query optimization techniques through indexing
- Provide reproducible performance benchmarking methodology
- Create a foundation for future digital banking applications

## Database Architecture

### Entity-Relationship Model

The system consists of 10 main entities:

**Strong Entities:**
- **Cliente** (Customer): Personal information and contact details
- **Cuenta** (Account): Bank accounts with balances and status
- **Préstamo** (Loan): Credit contracts with terms and conditions
- **Transacción** (Transaction): Superclass for all transaction types

**Weak Entity:**
- **Tarjeta** (Card): Payment cards dependent on accounts (composite primary key)

**Transaction Subclasses (Generalization-Specialization):**
- **Depósito** (Deposit): Cash deposits
- **Retiro** (Withdrawal): Cash withdrawals
- **Transferencia** (Transfer): Account-to-account transfers
- **Pago_Prestamo** (Loan Payment): Loan installment payments
- **Desembolso_Prestamo** (Loan Disbursement): Loan fund disbursements

### Entity-Relationship Diagram

```mermaid
erDiagram
    CLIENTE ||--|{ CUENTA : "tiene (1:N)"
    CLIENTE ||--|{ PRESTAMO : "solicita (1:N)"
    CUENTA ||--|{ TARJETA : "asocia (1:N)"
    CUENTA ||--|{ TRANSACCION : "registra (1:N)"
    CUENTA ||--|{ TRANSFERENCIA : "envía (1:N)"
    PRESTAMO ||--|{ PAGO_PRESTAMO : "genera (1:N)"
    PRESTAMO ||--|{ DESEMBOLSO_PRESTAMO : "entrega (1:N)"
    TRANSACCION ||--|| DEPOSITO : "es (1:1)"
    TRANSACCION ||--|| RETIRO : "es (1:1)"
    TRANSACCION ||--|| TRANSFERENCIA : "es (1:1)"
    TRANSACCION ||--|| PAGO_PRESTAMO : "es (1:1)"
    TRANSACCION ||--|| DESEMBOLSO_PRESTAMO : "es (1:1)"
```



## Relational Model

The database follows Third Normal Form (3NF), ensuring:

- **1NF**: All attributes contain atomic values
- **2NF**: No partial dependencies on composite keys
- **3NF**: No transitive dependencies

```mermaid
erDiagram
    CLIENTE ||--|{ CUENTA : "tiene (1:N)"
    CLIENTE ||--|{ PRESTAMO : "solicita (1:N)"
    CUENTA ||--|{ TARJETA : "asocia (1:N)"
    CUENTA ||--|{ TRANSACCION : "registra (1:N)"
    CUENTA ||--|{ TRANSFERENCIA : "envía (1:N)"
    PRESTAMO ||--|{ PAGO_PRESTAMO : "genera (1:N)"
    PRESTAMO ||--|{ DESEMBOLSO_PRESTAMO : "entrega (1:N)"
    TRANSACCION ||--|| DEPOSITO : "es (1:1)"
    TRANSACCION ||--|| RETIRO : "es (1:1)"
    TRANSACCION ||--|| TRANSFERENCIA : "es (1:1)"
    TRANSACCION ||--|| PAGO_PRESTAMO : "es (1:1)"
    TRANSACCION ||--|| DESEMBOLSO_PRESTAMO : "es (1:1)"

    CLIENTE {
        bigint cliente_id PK
        varchar(20) dni UK
        varchar(50) nombre
        varchar(50) apellido
        varchar(100) email UK
        varchar(15) telefono
        varchar(200) direccion
    }

    CUENTA {
        bigint cuenta_id PK
        bigint cliente_id FK
        varchar(20) tipo
        numeric(15,2) saldo
        date fecha_apertura
        varchar(20) estado
    }

    PRESTAMO {
        bigint prestamo_id PK
        bigint cliente_id FK
        varchar(30) tipo
        numeric(15,2) monto
        numeric(15,2) saldo_actual
        numeric(6,4) tasa_interes
        date fecha_inicio
        date fecha_fin
        smallint cuotas
        varchar(20) estado
    }

    TRANSACCION {
        bigint transaccion_id PK
        bigint cuenta_id FK
        timestamp fecha
        numeric(15,2) monto
        varchar(200) descripcion
    }

    TARJETA {
        bigint tarjeta_id PK
        bigint cuenta_id FK
        varchar(16) numero_tarjeta UK
        varchar(20) tipo
        date fecha_emision
        date fecha_vencimiento
        varchar(20) estado
        numeric(15,2) limite_credito
    }

    DEPOSITO {
        bigint transaccion_id PK, FK
        varchar(50) canal
        varchar(100) ubicacion
    }

    RETIRO {
        bigint transaccion_id PK, FK
        varchar(50) canal
        varchar(100) ubicacion
    }

    TRANSFERENCIA {
        bigint transaccion_id PK, FK
        bigint cuenta_destino FK
    }

    PAGO_PRESTAMO {
        bigint transaccion_id PK, FK
        bigint prestamo_id FK
        smallint numero_cuota
        varchar(20) tipo
        numeric(15,2) saldo_restante
        numeric(15,2) interes_pagado
        numeric(15,2) capital_pagado
    }

    DESEMBOLSO_PRESTAMO {
        bigint transaccion_id PK, FK
        bigint prestamo_id FK
    }
```

### Schema Overview

```
Cliente(cliente_id, dni, nombre, apellido, email, telefono, direccion)
Cuenta(cuenta_id, cliente_id, tipo, saldo, fecha_apertura, estado)
Prestamo(prestamo_id, cliente_id, tipo, monto, saldo_actual, tasa_interes, fecha_inicio, fecha_fin, cuotas, estado)
Transaccion(transaccion_id, cuenta_id, fecha, monto, descripcion)
Deposito(transaccion_id, canal, ubicacion)
Retiro(transaccion_id, canal, ubicacion)
Transferencia(transaccion_id, cuenta_destino)
Pago_Prestamo(transaccion_id, prestamo_id, numero_cuota, tipo, saldo_restante, interes_pagado, capital_pagado)
Desembolso_Prestamo(transaccion_id, prestamo_id)
Tarjeta(tarjeta_id, cuenta_id, numero_tarjeta, tipo, fecha_emision, fecha_vencimiento, estado, limite_credito)
```

## Data Integrity and Normalization

### Constraints Implemented

- **Primary Keys**: BIGSERIAL auto-increment for strong entities, composite key for Tarjeta
- **Foreign Keys**: All relationships enforced with referential integrity
- **UNIQUE Constraints**: DNI, email, card numbers
- **CHECK Constraints**: Non-negative balances, valid status values, positive installments
- **NOT NULL Constraints**: Required fields for data completeness
- **ON DELETE CASCADE**: Transaction subclasses cascade deletions
- **ON DELETE RESTRICT**: Prevents deletion of accounts involved in transfers

### Normalization Analysis

All tables satisfy Third Normal Form (3NF):
- No redundant data
- No update anomalies
- All non-key attributes fully functionally dependent on primary keys
- No transitive dependencies

## Technology Stack

- **Database**: PostgreSQL 15+
- **Language**: Python 3.8+
- **Libraries**: psycopg2, python-dotenv
- **Containerization**: Docker & Docker Compose
- **Development**: SQL, PL/pgSQL

## Repository Structure

```
.
├── docs/                      # Documentation
│   ├── requirements.md        # Business requirements
│   ├── business_rules.md      # Semantic rules
│   ├── er_diagram.md          # ER diagram (Mermaid)
│   ├── relational_model.md    # Relational schema
│   ├── data_dictionary.md     # Complete data dictionary
│   └── normalization.md       # 3NF analysis
├── schema/                    # Database schema
│   ├── create_tables.sql      # Table creation script
│   ├── drop_tables.sql        # Table drop script
│   └── generate_data.sql      # SQL data generation
├── data/                      # Data generation
│   └── generate_data.py       # Python data generator
├── queries/                   # SQL queries
│   ├── query1_original.sql    # High-Value Customers
│   ├── query2_original.sql    # Loan Analysis
│   ├── query3_original.sql    # Default Risk Assessment
│   ├── query4_original.sql    # Financial Dashboard
│   ├── query2_fixed.sql       # Fixed version
│   ├── query3_fixed.sql       # Fixed version
│   ├── query4_fixed.sql       # Fixed version
│   └── query_documentation.md # Query documentation
├── optimization/              # Query optimization
│   ├── indexes_query1.sql     # Indexes for query 1
│   ├── indexes_query2.sql     # Indexes for query 2
│   ├── indexes_query3.sql     # Indexes for query 3
│   ├── indexes_query4.sql     # Indexes for query 4
│   ├── create_all_indexes.sql # All indexes
│   └── drop_indexes.sql       # Drop secondary indexes
├── benchmarks/                # Performance testing
│   ├── benchmark.py           # Benchmark automation
│   └── results.csv           # Benchmark results (generated)
├── tests/                     # Integrity tests
│   └── integrity_tests.sql    # Data integrity validation
├── docker-compose.yml         # Docker configuration
├── requirements.txt            # Python dependencies
├── .env.example              # Environment variables template
└── .gitignore                # Git ignore rules
```

## Synthetic Data Generation

The project includes a synthetic data generator that creates realistic banking data for testing and benchmarking.

### Features

- Configurable data volume (1K, 10K, 100K, 1M customers)
- Environment variable configuration
- Reproducible data generation
- Respects all referential integrity constraints
- Generates all 10 tables including transaction subclasses

### Record Counts (for 1,000 customers)

- Cliente: ~1,000
- Cuenta: ~2,000 (2 per customer)
- Prestamo: ~300 (30% of customers)
- Transaccion: ~10,000 (5 per account)
- Deposito: ~3,333
- Retiro: ~3,333
- Transferencia: ~3,333
- Desembolso_Prestamo: ~1,428
- Pago_Prestamo: ~1,428
- Tarjeta: ~2,000 (1 per account)

## Advanced SQL Queries

The project includes four complex business queries demonstrating advanced SQL techniques:

### Query 1: High-Value Customers
Identifies the top 100 customers by transaction volume in the last 30 days with more than 5 transactions.

**Techniques:** JOINs, date filtering, aggregation, HAVING clause, LIMIT

### Query 2: Loan Analysis
Lists active loans with risk assessment based on outstanding debt percentage.

**Techniques:** JOINs, CASE expressions, date calculations, risk classification

### Query 3: Default Risk Assessment
Identifies the 100 loans with highest default risk based on debt proportion.

**Techniques:** JOINs, CASE expressions, date calculations, risk ordering

### Query 4: Consolidated Financial Dashboard
Provides a comprehensive view of each customer's financial position including accounts, loans, balances, and recent activity.

**Techniques:** LEFT JOINs, correlated subqueries, CTEs (fixed version), multiple aggregations

## Query Optimization

### Indexing Strategy

The project implements a comprehensive indexing strategy based on query execution plan analysis:

**Index Types:**
- **B-tree indexes**: Default for equality and range queries
- **Composite indexes**: Multi-column for complex filters
- **Foreign key indexes**: Accelerate JOIN operations
- **Date range indexes**: Optimize temporal filters

### Indexes Implemented

| Index | Table | Columns | Purpose |
|-------|-------|---------|---------|
| idx_transaccion_cuenta_fecha | Transaccion | (cuenta_id, fecha) | Temporal filters + JOINs |
| idx_cuenta_cliente | Cuenta | cliente_id | Cliente-Cuenta JOIN |
| idx_prestamo_fecha_fin | Prestamo | fecha_fin | Active loan filter |
| idx_prestamo_cliente | Prestamo | cliente_id | Cliente-Prestamo JOIN |
| idx_prestamo_fecha_inicio | Prestamo | fecha_inicio | Days elapsed calculation |
| idx_tarjeta_cuenta | Tarjeta | cuenta_id | Tarjeta-Cuenta JOIN |

### Performance Analysis

Using `EXPLAIN (ANALYZE, BUFFERS)` to evaluate:
- Sequential Scan vs Index Scan
- Index Only Scan optimization
- Join strategies (Nested Loop, Hash Join, Merge Join)
- Sorting and aggregation costs
- Planning and execution times

## Performance Benchmarking

### Methodology

The benchmarking follows a rigorous protocol:

1. **Environment Setup**: Load data, update statistics (VACUUM ANALYZE)
2. **Baseline Measurement**: Execute queries 5 times without secondary indexes (discard first as warm-up)
3. **Index Creation**: Add optimization indexes, update statistics
4. **Optimized Measurement**: Execute queries 5 times with indexes (discard first as warm-up)
5. **Analysis**: Calculate average, standard deviation, and percentage improvement

### Test Scenarios

- **1K**: 1,000 customers (baseline)
- **10K**: 10,000 customers
- **100K**: 100,000 customers
- **1M**: 1,000,000 customers (resource-intensive)

### Expected Improvements

Based on original analysis:

| Query | Expected Improvement |
|-------|---------------------|
| Query 1 | 70-80% |
| Query 2 | 80-90% |
| Query 3 | 60-75% |
| Query 4 | 85-95% |

## Getting Started

### Prerequisites

- Docker and Docker Compose
- Python 3.8+
- PostgreSQL client (optional, for direct access)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd banking-database
```

2. Copy environment variables:
```bash
cp .env.example .env
```

3. Install Python dependencies:
```bash
pip install -r requirements.txt
```

4. Start PostgreSQL with Docker:
```bash
docker-compose up -d
```

5. Wait for PostgreSQL to be ready:
```bash
docker-compose logs -f postgres
```

### Initialize Database

1. Create tables:
```bash
psql -h localhost -U postgres -d banking_db -f schema/create_tables.sql
```

Or use Docker exec:
```bash
docker exec -i banking_db psql -U postgres -d banking_db < schema/create_tables.sql
```

### Generate Data

Using Python script:
```bash
python data/generate_data.py
```

Or using SQL script:
```bash
psql -h localhost -U postgres -d banking_db -f schema/generate_data.sql
```

Configure data volume in `.env`:
```
NUM_CUSTOMERS=1000
```

### Run Queries

Execute individual queries:
```bash
psql -h localhost -U postgres -d banking_db -f queries/query1_original.sql
```

### Run Benchmarks

```bash
python benchmarks/benchmark.py
```

Results will be saved to `benchmarks/results.csv`.

### Run Integrity Tests

```bash
psql -h localhost -U postgres -d banking_db -f tests/integrity_tests.sql
```

## Usage Examples

### Example 1: Generate 10K records
```bash
# Set in .env
NUM_CUSTOMERS=10000

# Run generator
python data/generate_data.py
```

### Example 2: Test a specific query with EXPLAIN
```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.cliente_id, c.nombre, COUNT(t.transaccion_id)
FROM cliente c
JOIN cuenta cu ON cu.cliente_id = c.cliente_id
JOIN transaccion t ON t.cuenta_id = cu.cuenta_id
WHERE t.fecha >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY c.cliente_id;
```

### Example 3: Create indexes and compare performance
```sql
-- Check execution time without indexes
\timing on
SELECT * FROM queries/query1_original.sql;

-- Create indexes
\i optimization/create_all_indexes.sql

-- Check execution time with indexes
SELECT * FROM queries/query1_original.sql;
```

## Limitations

- **Risk Classifications**: Risk levels (ALTO/MEDIO/BAJO) and activity thresholds are demonstration rules, not validated financial models
- **Data Generation**: Synthetic data may not reflect real-world banking patterns
- **Query 3 Sorting**: Original query had text-based sorting bug (fixed in query3_fixed.sql)
- **Query 2 Filter**: Original query lacked active loan status filter (fixed in query2_fixed.sql)
- **Query 4 Duplicates**: Original query had potential sum duplication (fixed in query4_fixed.sql with CTE)
- **Scale**: Architecture suitable up to 1-5 million records; beyond that, consider partitioning, caching, or distributed systems

## Future Improvements

- **Partitioning**: Implement table partitioning by date ranges for large-scale deployments
- **Materialized Views**: Cache expensive aggregations for dashboard queries
- **Stored Procedures**: Encapsulate business logic in database functions
- **Triggers**: Automate balance updates and constraint enforcement
- **Full-Text Search**: Implement search capabilities for customer data
- **API Layer**: REST/GraphQL API for application integration
- **Monitoring**: Database performance monitoring and alerting
- **Backup Strategy**: Automated backup and point-in-time recovery

## Experimental Results

Benchmark results from the original implementation demonstrate significant performance improvements with proper indexing:

### Query Performance Comparison

![Query 1 Performance](images/hito2_-12.png)

![Query 2 Performance](images/hito2_-13.png)

![Query 3 Performance](images/hito2_-14.png)

![Query 4 Performance](images/hito2_-15.png)

### Execution Time Analysis

![Execution Time Comparison](images/hito2_-17.png)

![Performance Improvement Percentage](images/hito2_-18.png)

### Benchmark Methodology

The original implementation followed a rigorous protocol:
1. Generate synthetic data (1K, 10K, 100K, 1M customers)
2. Update PostgreSQL statistics (VACUUM ANALYZE)
3. Execute queries 5 times without indexes (discard first as warm-up)
4. Create optimization indexes
5. Execute queries 5 times with indexes (discard first as warm-up)
6. Calculate average, standard deviation, and percentage improvement

To generate your own results:
```bash
# Generate 1K data
NUM_CUSTOMERS=1000 python data/generate_data.py

# Run benchmarks
python benchmarks/benchmark.py

# View results
cat benchmarks/results.csv
```

## Documentation

- [Requirements Analysis](docs/requirements.md)
- [Business Rules](docs/business_rules.md)
- [ER Diagram](docs/er_diagram.md)
- [Relational Model](docs/relational_model.md)
- [Data Dictionary](docs/data_dictionary.md)
- [Normalization Analysis](docs/normalization.md)
- [Query Documentation](queries/query_documentation.md)

## License

This project is reconstructed from an academic database course assignment for professional portfolio purposes. Original design and implementation by the course collaborators.


