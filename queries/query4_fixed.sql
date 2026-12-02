-- Query 4: Consolidated Customer Financial Dashboard (FIXED)
-- Fix: Use CTE to avoid repeated subqueries and prevent duplicate sums
-- Business Objective: Show consolidated financial position of each customer

WITH customer_transactions AS (
    -- Pre-calculate transactions per customer to avoid repeated subqueries
    SELECT
        cu.cliente_id,
        COUNT(*) AS transacciones_mes
    FROM Transaccion tr
    INNER JOIN Cuenta cu ON tr.cuenta_id = cu.cuenta_id
    WHERE tr.fecha >= CURRENT_DATE - INTERVAL '30 days'
    GROUP BY cu.cliente_id
),
customer_aggregates AS (
    -- Pre-calculate account and loan aggregates with proper handling
    SELECT
        c.cliente_id,
        c.dni,
        c.nombre || ' ' || c.apellido AS nombre_completo,
        COUNT(DISTINCT cu.cuenta_id) AS total_cuentas,
        COALESCE(SUM(DISTINCT cu.saldo), 0) AS saldo_total,  -- DISTINCT to prevent duplicates
        COUNT(DISTINCT p.prestamo_id) AS total_prestamos,
        COALESCE(SUM(DISTINCT p.saldo_actual), 0) AS deuda_total  -- DISTINCT to prevent duplicates
    FROM Cliente c
    LEFT JOIN Cuenta cu ON c.cliente_id = cu.cliente_id
    LEFT JOIN Prestamo p ON c.cliente_id = p.cliente_id
    GROUP BY c.cliente_id, c.dni, c.nombre, c.apellido
)
SELECT
    ca.cliente_id,
    ca.dni,
    ca.nombre_completo,
    ca.total_cuentas,
    ca.saldo_total,
    ca.total_prestamos,
    ca.deuda_total,
    COALESCE(ct.transacciones_mes, 0) AS transacciones_mes,
    CASE
        WHEN COALESCE(ct.transacciones_mes, 0) > 50 THEN 'MUY_ALTO'
        WHEN COALESCE(ct.transacciones_mes, 0) > 20 THEN 'ALTO'
        ELSE 'MEDIO'
    END AS nivel_actividad
FROM customer_aggregates ca
LEFT JOIN customer_transactions ct ON ca.cliente_id = ct.cliente_id
WHERE ca.total_cuentas > 0
ORDER BY ca.saldo_total DESC
LIMIT 500;
