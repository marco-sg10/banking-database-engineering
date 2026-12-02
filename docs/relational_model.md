# Relational Model

## Schema Definition

From the Entity-Relationship model, the following normalized relational schema is derived, representing the entities, subclasses, and main relationships of the system:

```
Cliente(cliente_id, email, dni, apellido, dirección, nombre, teléfono)
Tarjeta(tarjeta_id, C.cuenta_id → Cuenta, fecha_emisión, número_tarjeta, tipo, fecha_vencimiento)
Cuenta(cuenta_id, C.cliente_id → Cliente, saldo, tipo, fecha_apertura)
Transacción(transaccion_id, C.cuenta_id → Cuenta, fecha, descripción, monto)
Pago_prestamo(T.transaccion_id → Transacción, P.prestamo_id → Préstamo, número_cuota, tipo, saldo_restante)
Desembolso_prestamo(T.transaccion_id → Transacción, P.prestamo_id → Préstamo)
Depósito(T.transaccion_id → Transacción, canal, ubicación)
Retiro(T.transaccion_id → Transacción, canal, ubicación)
Transferencia(T.transaccion_id → Transacción)
Préstamo(prestamo_id, C.cliente_id → Cliente, tipo, monto, saldo_actual, tasa_interés, fecha_inicio, cuotas, fecha_fin)
```

## Transformation Specifications

### Entities
Strong entities (Cliente, Cuenta, Prestamo, Transaccion) are transformed directly into relations with their respective primary keys.

### Weak Entities
Tarjeta is a weak entity, dependent on Cuenta. Its existence requires the reference of a valid account (cuenta_id) and an associated customer (cliente_id).

### Superclass/Subclass Entities
The Transaccion entity is implemented as a general superclass. Each transaction type (Depósito, Retiro, Transferencia, Pago_prestamo, Desembolso_prestamo) is modeled as a sub-table with a foreign key to the Transaccion superclass, inheriting its identifier.

### Binary Relationships

**Cliente–Cuenta: 1:N**
- Each customer can have several accounts, but each account belongs to a single customer
- Represented by cuenta.cliente_id → cliente.cliente_id

**Cliente–Préstamo: 1:N**
- Each customer can request several loans, but each loan belongs to a single customer
- Represented by prestamo.cliente_id → cliente.cliente_id

**Cuenta–Tarjeta: (0,N)–(1,1)**
- An account can be associated with several cards, but each card belongs exclusively to one account
- The relationship "asocia" defines a dependency hierarchy where cards are identified based on the account they belong to

**Préstamo–Pago_prestamo: 1:N**
- A loan can generate several payments, but each payment is associated with a single loan
- Represented by pago_prestamo.prestamo_id → prestamo.prestamo_id

**Préstamo–Desembolso_prestamo: 1:N**
- Each loan can have one or more disbursements, but each disbursement belongs to a single loan

**Cuenta–Transferencia: (0,N)–(1,1)**
- Each account can send multiple transfers, but every transfer is associated exactly with a single source account
- This relationship represents the action of sending funds from the account that originates the transaction

### Ternary Relationships
No explicit ternary relationships exist in the model. However, the transaction schema indirectly covers the relationship between Cuenta, Cliente and Préstamo through payment and disbursement transactions.
