-- Query 2: Loan Analysis (FIXED)
-- Fix: Added filter for active loans (estado = 'vigente')
-- Business Objective: List active loans that haven't expired yet

SELECT
    p.prestamo_id,
    c.nombre || ' ' || c.apellido AS cliente,
    p.monto,
    p.saldo_actual,
    (p.fecha_fin - CURRENT_DATE) AS dias_restantes,
    CASE
        WHEN p.saldo_actual > p.monto * 0.8 THEN 'ALTO'
        WHEN p.saldo_actual > p.monto * 0.5 THEN 'MEDIO'
        ELSE 'BAJO'
    END AS nivel_riesgo
FROM prestamo p
JOIN cliente c ON c.cliente_id = p.cliente_id
WHERE p.fecha_fin >= CURRENT_DATE
AND p.estado = 'vigente';  -- Added: Filter for active loans only
