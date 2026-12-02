# Entity-Relationship Diagram

## Mermaid ER Diagram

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

## Model Specifications

### Weak Entity
**Tarjeta** is considered a weak entity, as it depends on the existence of a Cuenta and a Cliente. Its identifier (tarjeta_id) is partially determined by the primary key of Cuenta.

### Inheritance (Generalization-Specialization)
Transactions are modeled with inheritance (generalization-specialization) from the Transaccion superclass and its subclasses: Deposito, Retiro, Transferencia, Pago_prestamo and Desembolso_prestamo.

### Relationships
The relationships (tiene, asocia, solicita, genera, registra) guarantee referential integrity and reflect the defined cardinalities (1:N, 1:1 or N:M depending on the case).

- Each Cliente can have multiple Cuentas, but every Cuenta belongs to a single Cliente
- The model allows future extensions such as insurance, credit history or integration with external payment systems

## Original ER Diagram

![Original ER Diagram from Hito I](../images/hito1_-002.png)
