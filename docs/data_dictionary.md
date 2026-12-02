# Data Dictionary

## Cliente (Customer)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| cliente_id | bigint | X | | Unique customer identifier |
| dni | varchar(20) | | | National ID or passport of the customer |
| nombre | varchar(50) | | | Customer's first name |
| apellido | varchar(50) | | | Customer's last name |
| email | varchar(100) | | | Customer's email address |
| telefono | varchar(15) | | | Customer's contact phone number |
| direccion | varchar(200) | | | Customer's home address |

## Cuenta (Account)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| cuenta_id | bigint | X | | Unique bank account identifier |
| cliente_id | bigint | | X | Reference to the account owner customer |
| tipo | varchar(20) | | | Account type (savings, checking, time deposit) |
| saldo | numeric(15,2) | | | Current account balance in local currency |
| fecha_apertura | date | | | Date when the account was opened |
| estado | varchar(20) | | | Account status (active, inactive, blocked, closed) |

## Transaccion (Transaction)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| transaccion_id | bigint | X | | Unique transaction identifier |
| cuenta_id | bigint | | X | Reference to the source account of the transaction |
| fecha | timestamp | | | Date and time when the transaction was performed |
| monto | numeric(15,2) | | | Transaction amount |
| descripcion | varchar(200) | | | Transaction description or concept |
| tipo_transaccion | varchar(20) | | | Transaction type (deposit, withdrawal, transfer, etc.) |

## Deposito (Deposit)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| transaccion_id | bigint | X | X | Reference to the deposit transaction |
| canal | varchar(50) | | | Channel through which the deposit was made (teller, ATM, transfer) |
| ubicacion | varchar(100) | | | Location where the deposit was made (branch, ATM) |

## Retiro (Withdrawal)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| transaccion_id | bigint | X | X | Reference to the withdrawal transaction |
| canal | varchar(50) | | | Channel through which the withdrawal was made (teller, ATM) |
| ubicacion | varchar(100) | | | Location where the withdrawal was made (branch, ATM) |

## Transferencia (Transfer)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| transaccion_id | bigint | X | X | Reference to the transfer transaction |
| cuenta_destino | bigint | | X | Reference to the destination account |

## Préstamo (Loan)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| prestamo_id | bigint | X | | Unique loan identifier |
| cliente_id | bigint | | X | Reference to the loan applicant customer |
| tipo | varchar(30) | | | Loan type (personal, mortgage, vehicle, etc.) |
| monto | numeric(15,2) | | | Total loan amount granted |
| saldo_actual | numeric(15,2) | | | Outstanding loan balance |
| tasa_interes | numeric(6,4) | | | Annual interest rate applied to the loan (e.g., 12.5000) |
| fecha_inicio | date | | | Date when the loan starts |
| fecha_fin | date | | | Date when the loan ends |
| cuotas | smallint | | | Total number of loan installments |
| estado | varchar(20) | | | Loan status (active, paid, overdue, cancelled) |

## Desembolso_Prestamo (Loan Disbursement)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| transaccion_id | bigint | X | X | Reference to the disbursement transaction |
| prestamo_id | bigint | | X | Reference to the loan corresponding to the disbursement |

## Pago_Prestamo (Loan Payment)

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| transaccion_id | bigint | X | X | Reference to the payment transaction |
| prestamo_id | bigint | | X | Reference to the loan to which the payment is made |
| numero_cuota | smallint | | | Sequential number of the paid installment |
| tipo | varchar(20) | | | Payment type (regular installment, advance, full payment) |
| saldo_restante | numeric(15,2) | | | Outstanding loan balance after payment |
| interes_pagado | numeric(15,2) | | | Interest amount included in the payment |
| capital_pagado | numeric(15,2) | | | Principal (capital) amount included in the payment |

## Tarjeta (Card) - Weak Entity

| Field Name | Data Type | PK | FK | Description |
|------------|------------|----|----|-------------|
| tarjeta_id | bigint | X | | Unique card identifier. Part of the composite primary key dependent on the account |
| cuenta_id | bigint | X | X | Reference to the account the card belongs to. Determines its existence (dependency relationship) |
| numero_tarjeta | varchar(16) | | | Unique 16-digit card number |
| tipo | varchar(20) | | | Card type (debit, credit) |
| fecha_emision | date | | | Card issue date |
| fecha_vencimiento | date | | | Card expiration date |
| estado | varchar(20) | | | Current card status (active, blocked, expired, cancelled) |
| limite_credito | numeric(15,2) | | | Available credit limit (for credit cards only) |
