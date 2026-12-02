-- Indexes for Query 2: Loan Analysis
-- Based on Hito II optimization plan

-- Index for date range filter on loan end date
CREATE INDEX idx_prestamo_fecha_fin
ON Prestamo (fecha_fin);

-- Index for join Prestamo - Cliente
CREATE INDEX idx_prestamo_cliente
ON Prestamo (cliente_id);

-- Expected improvement: 80-90% reduction in execution time
