-- Create all indexes for all queries
-- Combines indexes from all query optimization plans

-- Query 1 indexes
CREATE INDEX idx_transaccion_cuenta_fecha ON Transaccion (cuenta_id, fecha);
CREATE INDEX idx_cuenta_cliente ON Cuenta (cliente_id);

-- Query 2 indexes
CREATE INDEX idx_prestamo_fecha_fin ON Prestamo (fecha_fin);
CREATE INDEX idx_prestamo_cliente ON Prestamo (cliente_id);

-- Query 3 indexes
CREATE INDEX idx_prestamo_fecha_inicio ON Prestamo (fecha_inicio);

-- Query 4 indexes
CREATE INDEX idx_tarjeta_cuenta ON Tarjeta (cuenta_id);

-- Note: Some indexes are shared between queries (e.g., idx_cuenta_cliente, idx_prestamo_cliente)
