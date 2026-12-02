-- Query 3: Default Risk Assessment (FIXED)
-- Fix: Changed ORDER BY to use numeric risk level instead of text
-- Business Objective: Get the 100 loans with highest default risk

SELECT
    c.cliente_id,
    c.nombre || ' ' || c.apellido AS nombre,
    p.monto,
    p.saldo_actual,
    (CURRENT_DATE - p.fecha_inicio) AS dias_transcurridos,
    CASE
        WHEN p.saldo_actual > p.monto * 0.7 THEN 'RIESGO ALTO'
        WHEN p.saldo_actual > p.monto * 0.4 THEN 'RIESGO MEDIO'
        ELSE 'RIESGO BAJO'
    END AS riesgo_mora,
    -- Added numeric risk level for correct sorting
    CASE
        WHEN p.saldo_actual > p.monto * 0.7 THEN 3
        WHEN p.saldo_actual > p.monto * 0.4 THEN 2
        ELSE 1
    END AS riesgo_orden
FROM prestamo p
JOIN cliente c ON c.cliente_id = p.cliente_id
ORDER BY riesgo_orden DESC, p.saldo_actual DESC  -- Fixed: Sort by numeric risk level
LIMIT 100;
