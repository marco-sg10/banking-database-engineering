-- Indexes for Query 4: Consolidated Customer Financial Dashboard
-- Based on Hito II optimization plan

-- Critical index for temporal subqueries
CREATE INDEX idx_transaccion_cuenta_fecha_q4
ON Transaccion (cuenta_id, fecha);

-- Indexes for main joins
CREATE INDEX idx_cuenta_cliente_q4
ON Cuenta (cliente_id);

CREATE INDEX idx_prestamo_cliente_q4
ON Prestamo (cliente_id);

CREATE INDEX idx_tarjeta_cuenta
ON Tarjeta (cuenta_id);

-- Expected improvement: 85-95% reduction in execution time
-- (repeated subqueries are extremely costly without indexes)
