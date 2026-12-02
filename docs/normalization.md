# Database Normalization Analysis

## Normalization to Third Normal Form (3NF)

The relational model has been designed to achieve Third Normal Form (3NF), which guarantees:
- Elimination of redundant data
- Prevention of update anomalies
- Maintenance of data integrity

## Functional Dependencies

### Cliente
- cliente_id → dni, nombre, apellido, email, telefono, direccion
- dni → cliente_id (with UNIQUE constraint)

**Justification for 3NF:**
- cliente_id is the primary key
- All non-key attributes are fully functionally dependent on cliente_id
- No transitive dependencies exist
- **Status: 3NF ✓**

### Cuenta
- cuenta_id → cliente_id, tipo, saldo, fecha_apertura, estado
- cliente_id → (references Cliente)

**Justification for 3NF:**
- cuenta_id is the primary key
- All non-key attributes are fully functionally dependent on cuenta_id
- cliente_id is a foreign key, not a transitive dependency
- **Status: 3NF ✓**

### Préstamo
- prestamo_id → cliente_id, tipo, monto, saldo_actual, tasa_interes, fecha_inicio, fecha_fin, cuotas, estado
- cliente_id → (references Cliente)

**Justification for 3NF:**
- prestamo_id is the primary key
- All non-key attributes are fully functionally dependent on prestamo_id
- cliente_id is a foreign key, not a transitive dependency
- **Status: 3NF ✓**

### Transacción
- transaccion_id → cuenta_id, fecha, monto, descripcion
- cuenta_id → (references Cuenta)

**Justification for 3NF:**
- transaccion_id is the primary key
- All non-key attributes are fully functionally dependent on transaccion_id
- cuenta_id is a foreign key, not a transitive dependency
- **Status: 3NF ✓**

### Tarjeta (Weak Entity)
- (tarjeta_id, cuenta_id) → numero_tarjeta, tipo, fecha_emision, fecha_vencimiento, estado, limite_credito
- cuenta_id → (references Cuenta)

**Justification for 3NF:**
- Composite primary key (tarjeta_id, cuenta_id)
- All non-key attributes are fully functionally dependent on the complete primary key
- cuenta_id is both part of PK and a foreign key to Cuenta
- **Status: 3NF ✓**

### Transaction Subclasses

#### Deposito
- transaccion_id → canal, ubicacion
- transaccion_id → (references Transaccion)

**Justification for 3NF:**
- transaccion_id is the primary key (inherited from Transaccion)
- All non-key attributes are fully functionally dependent on transaccion_id
- **Status: 3NF ✓**

#### Retiro
- transaccion_id → canal, ubicacion
- transaccion_id → (references Transaccion)

**Justification for 3NF:**
- transaccion_id is the primary key (inherited from Transaccion)
- All non-key attributes are fully functionally dependent on transaccion_id
- **Status: 3NF ✓**

#### Transferencia
- transaccion_id → cuenta_destino
- transaccion_id → (references Transaccion)
- cuenta_destino → (references Cuenta)

**Justification for 3NF:**
- transaccion_id is the primary key (inherited from Transaccion)
- cuenta_destino is a foreign key, not a transitive dependency
- **Status: 3NF ✓**

#### Pago_Prestamo
- transaccion_id → prestamo_id, numero_cuota, tipo, saldo_restante, interes_pagado, capital_pagado
- transaccion_id → (references Transaccion)
- prestamo_id → (references Préstamo)

**Justification for 3NF:**
- transaccion_id is the primary key (inherited from Transaccion)
- All non-key attributes are fully functionally dependent on transaccion_id
- prestamo_id is a foreign key, not a transitive dependency
- **Status: 3NF ✓**

#### Desembolso_Prestamo
- transaccion_id → prestamo_id
- transaccion_id → (references Transaccion)
- prestamo_id → (references Préstamo)

**Justification for 3NF:**
- transaccion_id is the primary key (inherited from Transaccion)
- prestamo_id is a foreign key, not a transitive dependency
- **Status: 3NF ✓**

## Summary

All tables in the database schema satisfy the Third Normal Form (3NF) requirements:

1. **First Normal Form (1NF)**: All attributes contain atomic values (no repeating groups)
2. **Second Normal Form (2NF)**: All non-key attributes are fully functionally dependent on the entire primary key (no partial dependencies)
3. **Third Normal Form (3NF)**: No transitive dependencies exist (non-key attributes do not depend on other non-key attributes)

The use of foreign keys to establish relationships does not violate 3NF, as these are references to other tables' primary keys, not transitive dependencies within the same table.
