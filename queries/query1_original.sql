-- Query 1: High-Value Customers
-- Original from Hito II
-- Business Objective: Identify the 100 customers with highest transaction volume in the last 30 days
-- who have made more than 5 transactions in that period

SELECT
    c.cliente_id,
    c.dni,
    c.nombre || ' ' || c.apellido AS nombre_completo,
    c.email,
    COUNT(t.transaccion_id) AS total_transacciones,
    SUM(t.monto) AS monto_total
FROM cliente c
JOIN cuenta cu ON cu.cliente_id = c.cliente_id
JOIN transaccion t ON t.cuenta_id = cu.cuenta_id
WHERE t.fecha >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY c.cliente_id, c.dni, c.nombre, c.apellido, c.email
HAVING COUNT(t.transaccion_id) > 5
ORDER BY monto_total DESC
LIMIT 100;
