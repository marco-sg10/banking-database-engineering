-- Banking Database Schema
-- Based on Hito II - Physical Implementation
-- PostgreSQL 15+

-- Drop tables in correct order (respecting dependencies)
DROP TABLE IF EXISTS Tarjeta CASCADE;
DROP TABLE IF EXISTS Transferencia CASCADE;
DROP TABLE IF EXISTS Pago_Prestamo CASCADE;
DROP TABLE IF EXISTS Desembolso_Prestamo CASCADE;
DROP TABLE IF EXISTS Retiro CASCADE;
DROP TABLE IF EXISTS Deposito CASCADE;
DROP TABLE IF EXISTS Transaccion CASCADE;
DROP TABLE IF EXISTS Prestamo CASCADE;
DROP TABLE IF EXISTS Cuenta CASCADE;
DROP TABLE IF EXISTS Cliente CASCADE;

-- Cliente Table
CREATE TABLE Cliente (
    cliente_id BIGSERIAL PRIMARY KEY,
    dni VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    telefono VARCHAR(15),
    direccion VARCHAR(200)
);

-- Cuenta Table
CREATE TABLE Cuenta (
    cuenta_id BIGSERIAL PRIMARY KEY,
    cliente_id BIGINT NOT NULL REFERENCES Cliente (cliente_id),
    tipo VARCHAR(20),
    saldo NUMERIC(15,2) CHECK (saldo >= 0),
    fecha_apertura DATE,
    estado VARCHAR(20) CHECK (estado IN ('activa', 'inactiva', 'bloqueada', 'cerrada'))
);

-- Prestamo Table
CREATE TABLE Prestamo (
    prestamo_id BIGSERIAL PRIMARY KEY,
    cliente_id BIGINT NOT NULL REFERENCES Cliente (cliente_id),
    tipo VARCHAR(30),
    monto NUMERIC(15,2) CHECK (monto >= 0),
    saldo_actual NUMERIC(15,2) CHECK (saldo_actual >= 0),
    tasa_interes NUMERIC(6,4) CHECK (tasa_interes >= 0),
    fecha_inicio DATE,
    fecha_fin DATE,
    cuotas SMALLINT CHECK (cuotas > 0),
    estado VARCHAR(20)
);

-- Transaccion Table (Superclass)
CREATE TABLE Transaccion (
    transaccion_id BIGSERIAL PRIMARY KEY,
    cuenta_id BIGINT NOT NULL REFERENCES Cuenta (cuenta_id),
    fecha TIMESTAMP,
    monto NUMERIC(15,2) CHECK (monto >= 0),
    descripcion VARCHAR(200)
);

-- Deposito Table (Transaction Subclass)
CREATE TABLE Deposito (
    transaccion_id BIGINT PRIMARY KEY REFERENCES Transaccion (transaccion_id) ON DELETE CASCADE,
    canal VARCHAR(50),
    ubicacion VARCHAR(100)
);

-- Retiro Table (Transaction Subclass)
CREATE TABLE Retiro (
    transaccion_id BIGINT PRIMARY KEY REFERENCES Transaccion (transaccion_id) ON DELETE CASCADE,
    canal VARCHAR(50),
    ubicacion VARCHAR(100)
);

-- Transferencia Table (Transaction Subclass)
CREATE TABLE Transferencia (
    transaccion_id BIGINT PRIMARY KEY REFERENCES Transaccion (transaccion_id) ON DELETE CASCADE,
    cuenta_destino BIGINT NOT NULL REFERENCES Cuenta (cuenta_id) ON DELETE RESTRICT
);

-- Desembolso_Prestamo Table (Transaction Subclass)
CREATE TABLE Desembolso_Prestamo (
    transaccion_id BIGINT PRIMARY KEY REFERENCES Transaccion (transaccion_id) ON DELETE CASCADE,
    prestamo_id BIGINT NOT NULL REFERENCES Prestamo (prestamo_id)
);

-- Pago_Prestamo Table (Transaction Subclass)
CREATE TABLE Pago_Prestamo (
    transaccion_id BIGINT PRIMARY KEY REFERENCES Transaccion (transaccion_id) ON DELETE CASCADE,
    prestamo_id BIGINT NOT NULL REFERENCES Prestamo (prestamo_id),
    numero_cuota SMALLINT CHECK (numero_cuota > 0),
    tipo VARCHAR(20),
    saldo_restante NUMERIC(15,2),
    interes_pagado NUMERIC(15,2),
    capital_pagado NUMERIC(15,2)
);

-- Tarjeta Table (Weak Entity with Composite PK)
CREATE TABLE Tarjeta (
    tarjeta_id BIGINT,
    cuenta_id BIGINT,
    numero_tarjeta VARCHAR(16) UNIQUE,
    tipo VARCHAR(20) CHECK (tipo IN ('debito', 'credito')),
    fecha_emision DATE,
    fecha_vencimiento DATE,
    estado VARCHAR(20),
    limite_credito NUMERIC(15,2),
    PRIMARY KEY (tarjeta_id, cuenta_id),
    FOREIGN KEY (cuenta_id) REFERENCES Cuenta (cuenta_id)
);

-- Comments for documentation
COMMENT ON TABLE Cliente IS 'Customer information';
COMMENT ON TABLE Cuenta IS 'Bank accounts';
COMMENT ON TABLE Prestamo IS 'Loan contracts';
COMMENT ON TABLE Transaccion IS 'Transaction superclass';
COMMENT ON TABLE Deposito IS 'Deposit transactions';
COMMENT ON TABLE Retiro IS 'Withdrawal transactions';
COMMENT ON TABLE Transferencia IS 'Transfer transactions';
COMMENT ON TABLE Desembolso_Prestamo IS 'Loan disbursement transactions';
COMMENT ON TABLE Pago_Prestamo IS 'Loan payment transactions';
COMMENT ON TABLE Tarjeta IS 'Payment cards (weak entity)';
