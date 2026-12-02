-- Drop all secondary indexes (keep only PKs and FKs)
-- Used for benchmarking without indexes

DROP INDEX IF EXISTS idx_transaccion_cuenta_fecha;
DROP INDEX IF EXISTS idx_cuenta_cliente;
DROP INDEX IF EXISTS idx_prestamo_fecha_fin;
DROP INDEX IF EXISTS idx_prestamo_cliente;
DROP INDEX IF EXISTS idx_prestamo_cliente_q3;
DROP INDEX IF EXISTS idx_prestamo_fecha_inicio;
DROP INDEX IF EXISTS idx_transaccion_cuenta_fecha_q4;
DROP INDEX IF EXISTS idx_cuenta_cliente_q4;
DROP INDEX IF EXISTS idx_prestamo_cliente_q4;
DROP INDEX IF EXISTS idx_tarjeta_cuenta;
