-- Query 4: Consolidated Customer Financial Dashboard
-- Original from Hito II
-- Business Objective: Show consolidated financial position of each customer
-- with accounts, loans, balances, recent transactions, and activity level

SELECT
    c.cliente_id,
    c.dni,
    c.nombre || ' ' || c.apellido AS nombre_completo,
    COUNT(DISTINCT cu.cuenta_id) AS total_cuentas,
    COALESCE(SUM(cu.saldo), 0) AS saldo_total,
    COUNT(DISTINCT p.prestamo_id) AS total_prestamos,
    COALESCE(SUM(p.saldo_actual), 0) AS deuda_total,
    ( SELECT COUNT(*)
      FROM Transaccion tr
      INNER JOIN Cuenta cu2 ON tr.cuenta_id = cu2.cuenta_id
      WHERE cu2.cliente_id = c.cliente_id
      AND tr.fecha >= CURRENT_DATE - INTERVAL '30 days'
    ) AS transacciones_mes,
    CASE
        WHEN ( SELECT COUNT(*)
               FROM Transaccion tr
               INNER JOIN Cuenta cu2 ON tr.cuenta_id = cu2.cuenta_id
               WHERE cu2.cliente_id = c.cliente_id
               AND tr.fecha >= CURRENT_DATE - INTERVAL '30 days'
             ) > 50 THEN 'MUY_ALTO'
        WHEN ( SELECT COUNT(*)
               FROM Transaccion tr
               INNER JOIN Cuenta cu2 ON tr.cuenta_id = cu2.cuenta_id
               WHERE cu2.cliente_id = c.cliente_id
               AND tr.fecha >= CURRENT_DATE - INTERVAL '30 days'
             ) > 20 THEN 'ALTO'
        ELSE 'MEDIO'
    END AS nivel_actividad
FROM Cliente c
LEFT JOIN Cuenta cu ON c.cliente_id = cu.cliente_id
LEFT JOIN Prestamo p ON c.cliente_id = p.cliente_id
GROUP BY c.cliente_id, c.dni, c.nombre, c.apellido
HAVING COUNT(DISTINCT cu.cuenta_id) > 0
ORDER BY saldo_total DESC
LIMIT 500;
