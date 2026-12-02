-- Indexes for Query 1: High-Value Customers
-- Based on Hito II optimization plan

-- Composite index for temporal filter and join
CREATE INDEX idx_transaccion_cuenta_fecha
ON Transaccion (cuenta_id, fecha);

-- Index for join Cliente - Cuenta
CREATE INDEX idx_cuenta_cliente
ON Cuenta (cliente_id);

-- Expected improvement: 70-80% reduction in execution time
