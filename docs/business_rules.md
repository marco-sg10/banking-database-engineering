# Business Rules and Semantic Rules

## Semantic Rules

The Entity-Relationship model design is based on the following semantic rules that guarantee the integrity and coherence of the banking information system:

### Customer-Account Relationship
- A customer can have zero or more accounts, while each account must belong obligatorily to a single customer
- Each customer is registered with dni, apellido, nombre, dirección, teléfono, email and their unique identifier cliente_id
- Each account is registered with cuenta_id, saldo, tipo and fecha_apertura

### Account-Card Relationship
- An account can be associated with zero or more cards, but every card must be linked to a single account
- Card identification is performed through the composite key (tarjeta_id, cuenta_id)
- Each card is registered with tarjeta_id, fecha_emisión, número_tarjeta, tipo, fecha_vencimiento and the id of the associated account
- A customer can possess zero or more cards indirectly, through the accounts they own

### Customer-Loan Relationship
- A customer can request zero or more loans, but each loan belongs exclusively to a single customer
- Each loan is registered with tipo, monto, saldo_actual, tasa_interés, fecha_inicio, fecha_fin, cuotas and prestamo_id
- Every account or loan must be associated with a registered customer

### Account-Transaction Relationship
- An account can register zero or more transactions of any type (deposits, withdrawals, transfers, payments or loan disbursements), but each transaction is associated with a single account
- Each transaction has an id, fecha, monto and descripción, and belongs exactly to a specific type
- A customer can perform transactions through the account(s) they possess
- A transaction may be associated with a loan depending on the transaction type, or to a card through the account where it is registered

### Loan Transaction Relationships
- A loan can generate zero or more loan payments, but each payment is obligatorily associated with an existing loan
- A loan is delivered to a customer's account through one or more transactions of the loan disbursement type, but each disbursement is associated exclusively to a single loan
- Each transaction type must be associated with an existing account

### Transfer Relationship
- Each account can send zero or more transfers, but every transfer belongs exactly to a single source account

## Cardinalities and Participation Constraints

| Relationship | Cardinality | Participation |
|--------------|-------------|----------------|
| Cliente - Cuenta | 1:N | Total on Cuenta side |
| Cliente - Préstamo | 1:N | Total on Préstamo side |
| Cuenta - Tarjeta | 1:N | Partial on Tarjeta side (weak entity) |
| Cuenta - Transacción | 1:N | Total on Transacción side |
| Préstamo - Pago_Prestamo | 1:N | Total on Pago_Prestamo side |
| Préstamo - Desembolso_Prestamo | 1:N | Total on Desembolso_Prestamo side |
| Cuenta - Transferencia | 1:N | Total on Transferencia side |

## Entity Types

### Strong Entities
- Cliente (Customer)
- Cuenta (Account)
- Préstamo (Loan)
- Transacción (Transaction)

### Weak Entity
- Tarjeta (Card) - depends on Cuenta for existence. Its identifier (tarjeta_id) is partially determined by the primary key of Cuenta.

## Generalization and Specialization

The Transacción entity is implemented as a superclass. Each transaction type is modeled as a subclass with a foreign key to the Transacción superclass, inheriting its identifier:

**Subclasses:**
- Depósito (Deposit)
- Retiro (Withdrawal)
- Transferencia (Transfer)
- Pago_Prestamo (Loan Payment)
- Desembolso_Prestamo (Loan Disbursement)

This inheritance structure allows:
- Common attributes (transaccion_id, cuenta_id, fecha, monto, descripción) to be stored once in the superclass
- Specific attributes for each transaction type to be stored in respective subclass tables
- Type-specific queries and constraints
