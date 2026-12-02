-- Indexes for Query 3: Default Risk Assessment
-- Based on Hito II optimization plan

-- Index for loan start date (for days elapsed calculation)
CREATE INDEX idx_prestamo_fecha_inicio
ON Prestamo (fecha_inicio);

-- Index for join Prestamo - Cliente
CREATE INDEX idx_prestamo_cliente_q3
ON Prestamo (cliente_id);

-- Note: The original Hito II mentions additional indexes for transaction subclasses,
-- but Query 3 only joins Prestamo and Cliente tables, not Transaccion.
-- The original documentation may have had an inconsistency here.

-- Expected improvement: 60-75% reduction in execution time
