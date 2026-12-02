-- Query 3: Default Risk Assessment
-- Original from Hito II
-- Business Objective: Get the 100 loans with highest default risk,
-- showing loan amount, current balance, days elapsed, and risk classification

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
    END AS riesgo_mora
FROM prestamo p
JOIN cliente c ON c.cliente_id = p.cliente_id
ORDER BY riesgo_mora DESC
LIMIT 100;
