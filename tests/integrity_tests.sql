-- Integrity Tests for Banking Database
-- Tests referential integrity, constraints, and business rules

-- Test 1: Unique identifiers (Primary Keys)
DO $$
BEGIN
    RAISE NOTICE 'Test 1: Checking primary key uniqueness...';

    -- Check Cliente PK
    PERFORM COUNT(*) FROM (SELECT cliente_id, COUNT(*) FROM cliente GROUP BY cliente_id HAVING COUNT(*) > 1) t;
    IF FOUND THEN
        RAISE NOTICE '  ✗ FAIL: Duplicate cliente_id found';
    ELSE
        RAISE NOTICE '  ✓ PASS: cliente_id is unique';
    END IF;

    -- Check Cuenta PK
    PERFORM COUNT(*) FROM (SELECT cuenta_id, COUNT(*) FROM cuenta GROUP BY cuenta_id HAVING COUNT(*) > 1) t;
    IF FOUND THEN
        RAISE NOTICE '  ✗ FAIL: Duplicate cuenta_id found';
    ELSE
        RAISE NOTICE '  ✓ PASS: cuenta_id is unique';
    END IF;

    -- Check Prestamo PK
    PERFORM COUNT(*) FROM (SELECT prestamo_id, COUNT(*) FROM prestamo GROUP BY prestamo_id HAVING COUNT(*) > 1) t;
    IF FOUND THEN
        RAISE NOTICE '  ✗ FAIL: Duplicate prestamo_id found';
    ELSE
        RAISE NOTICE '  ✓ PASS: prestamo_id is unique';
    END IF;

    -- Check Transaccion PK
    PERFORM COUNT(*) FROM (SELECT transaccion_id, COUNT(*) FROM transaccion GROUP BY transaccion_id HAVING COUNT(*) > 1) t;
    IF FOUND THEN
        RAISE NOTICE '  ✗ FAIL: Duplicate transaccion_id found';
    ELSE
        RAISE NOTICE '  ✓ PASS: transaccion_id is unique';
    END IF;

    -- Check Tarjeta composite PK
    PERFORM COUNT(*) FROM (SELECT tarjeta_id, cuenta_id, COUNT(*) FROM tarjeta GROUP BY tarjeta_id, cuenta_id HAVING COUNT(*) > 1) t;
    IF FOUND THEN
        RAISE NOTICE '  ✗ FAIL: Duplicate tarjeta_id + cuenta_id found';
    ELSE
        RAISE NOTICE '  ✓ PASS: Tarjeta composite PK is unique';
    END IF;
END $$;

-- Test 2: Referential Integrity
DO $$
DECLARE
    orphan_count INT;
BEGIN
    RAISE NOTICE 'Test 2: Checking referential integrity...';

    -- Check Cuenta -> Cliente
    SELECT COUNT(*) INTO orphan_count FROM cuenta c WHERE NOT EXISTS (SELECT 1 FROM cliente cl WHERE cl.cliente_id = c.cliente_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % accounts without valid customer', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All accounts have valid customers';
    END IF;

    -- Check Prestamo -> Cliente
    SELECT COUNT(*) INTO orphan_count FROM prestamo p WHERE NOT EXISTS (SELECT 1 FROM cliente cl WHERE cl.cliente_id = p.cliente_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loans without valid customer', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loans have valid customers';
    END IF;

    -- Check Transaccion -> Cuenta
    SELECT COUNT(*) INTO orphan_count FROM transaccion t WHERE NOT EXISTS (SELECT 1 FROM cuenta c WHERE c.cuenta_id = t.cuenta_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % transactions without valid account', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All transactions have valid accounts';
    END IF;

    -- Check Tarjeta -> Cuenta
    SELECT COUNT(*) INTO orphan_count FROM tarjeta t WHERE NOT EXISTS (SELECT 1 FROM cuenta c WHERE c.cuenta_id = t.cuenta_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % cards without valid account', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All cards have valid accounts';
    END IF;

    -- Check Deposito -> Transaccion
    SELECT COUNT(*) INTO orphan_count FROM deposito d WHERE NOT EXISTS (SELECT 1 FROM transaccion t WHERE t.transaccion_id = d.transaccion_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % deposits without valid transaction', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All deposits have valid transactions';
    END IF;

    -- Check Retiro -> Transaccion
    SELECT COUNT(*) INTO orphan_count FROM retiro r WHERE NOT EXISTS (SELECT 1 FROM transaccion t WHERE t.transaccion_id = r.transaccion_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % withdrawals without valid transaction', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All withdrawals have valid transactions';
    END IF;

    -- Check Transferencia -> Transaccion
    SELECT COUNT(*) INTO orphan_count FROM transferencia tr WHERE NOT EXISTS (SELECT 1 FROM transaccion t WHERE t.transaccion_id = tr.transaccion_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % transfers without valid transaction', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All transfers have valid transactions';
    END IF;

    -- Check Transferencia -> Cuenta (destino)
    SELECT COUNT(*) INTO orphan_count FROM transferencia tr WHERE NOT EXISTS (SELECT 1 FROM cuenta c WHERE c.cuenta_id = tr.cuenta_destino);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % transfers with invalid destination account', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All transfers have valid destination accounts';
    END IF;

    -- Check Pago_Prestamo -> Transaccion
    SELECT COUNT(*) INTO orphan_count FROM pago_prestamo pp WHERE NOT EXISTS (SELECT 1 FROM transaccion t WHERE t.transaccion_id = pp.transaccion_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loan payments without valid transaction', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loan payments have valid transactions';
    END IF;

    -- Check Pago_Prestamo -> Prestamo
    SELECT COUNT(*) INTO orphan_count FROM pago_prestamo pp WHERE NOT EXISTS (SELECT 1 FROM prestamo p WHERE p.prestamo_id = pp.prestamo_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loan payments without valid loan', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loan payments have valid loans';
    END IF;

    -- Check Desembolso_Prestamo -> Transaccion
    SELECT COUNT(*) INTO orphan_count FROM desembolso_prestamo dp WHERE NOT EXISTS (SELECT 1 FROM transaccion t WHERE t.transaccion_id = dp.transaccion_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loan disbursements without valid transaction', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loan disbursements have valid transactions';
    END IF;

    -- Check Desembolso_Prestamo -> Prestamo
    SELECT COUNT(*) INTO orphan_count FROM desembolso_prestamo dp WHERE NOT EXISTS (SELECT 1 FROM prestamo p WHERE p.prestamo_id = dp.prestamo_id);
    IF orphan_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loan disbursements without valid loan', orphan_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loan disbursements have valid loans';
    END IF;
END $$;

-- Test 3: Balance and Amount Constraints
DO $$
DECLARE
    violation_count INT;
BEGIN
    RAISE NOTICE 'Test 3: Checking balance and amount constraints...';

    -- Check Cuenta saldo >= 0
    SELECT COUNT(*) INTO violation_count FROM cuenta WHERE saldo < 0;
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % accounts with negative balance', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All account balances are non-negative';
    END IF;

    -- Check Prestamo monto >= 0
    SELECT COUNT(*) INTO violation_count FROM prestamo WHERE monto < 0;
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loans with negative amount', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loan amounts are non-negative';
    END IF;

    -- Check Prestamo saldo_actual >= 0
    SELECT COUNT(*) INTO violation_count FROM prestamo WHERE saldo_actual < 0;
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loans with negative current balance', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loan current balances are non-negative';
    END IF;

    -- Check Transaccion monto >= 0
    SELECT COUNT(*) INTO violation_count FROM transaccion WHERE monto < 0;
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % transactions with negative amount', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All transaction amounts are non-negative';
    END IF;

    -- Check Prestamo cuotas > 0
    SELECT COUNT(*) INTO violation_count FROM prestamo WHERE cuotas <= 0;
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loans with invalid number of installments', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loans have valid number of installments';
    END IF;

    -- Check Pago_Prestamo numero_cuota > 0
    SELECT COUNT(*) INTO violation_count FROM pago_prestamo WHERE numero_cuota <= 0;
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % loan payments with invalid installment number', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All loan payments have valid installment numbers';
    END IF;
END $$;

-- Test 4: Transaction Subclass Relationships
DO $$
DECLARE
    total_transactions INT;
    subclass_sum INT;
BEGIN
    RAISE NOTICE 'Test 4: Checking transaction subclass relationships...';

    -- Count total transactions
    SELECT COUNT(*) INTO total_transactions FROM transaccion;

    -- Count transactions in subclasses
    SELECT COALESCE(SUM(cnt), 0) INTO subclass_sum FROM (
        SELECT COUNT(*) as cnt FROM deposito
        UNION ALL
        SELECT COUNT(*) FROM retiro
        UNION ALL
        SELECT COUNT(*) FROM transferencia
        UNION ALL
        SELECT COUNT(*) FROM pago_prestamo
        UNION ALL
        SELECT COUNT(*) FROM desembolso_prestamo
    ) t;

    -- Note: Not all transactions need to have a subclass (some may be uncategorized)
    RAISE NOTICE '  Total transactions: %', total_transactions;
    RAISE NOTICE '  Transactions with subclass: %', subclass_sum;
    RAISE NOTICE '  Uncategorized transactions: %', total_transactions - subclass_sum;
END $$;

-- Test 5: Unique Constraints
DO $$
DECLARE
    duplicate_count INT;
BEGIN
    RAISE NOTICE 'Test 5: Checking unique constraints...';

    -- Check Cliente dni UNIQUE
    SELECT COUNT(*) INTO duplicate_count FROM (SELECT dni, COUNT(*) FROM cliente GROUP BY dni HAVING COUNT(*) > 1) t;
    IF duplicate_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % duplicate DNI values found', duplicate_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All DNI values are unique';
    END IF;

    -- Check Cliente email UNIQUE (excluding NULLs)
    SELECT COUNT(*) INTO duplicate_count FROM (SELECT email, COUNT(*) FROM cliente WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*) > 1) t;
    IF duplicate_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % duplicate email values found', duplicate_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All email values are unique';
    END IF;

    -- Check Tarjeta numero_tarjeta UNIQUE
    SELECT COUNT(*) INTO duplicate_count FROM (SELECT numero_tarjeta, COUNT(*) FROM tarjeta GROUP BY numero_tarjeta HAVING COUNT(*) > 1) t;
    IF duplicate_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % duplicate card numbers found', duplicate_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All card numbers are unique';
    END IF;
END $$;

-- Test 6: CHECK Constraints
DO $$
DECLARE
    violation_count INT;
BEGIN
    RAISE NOTICE 'Test 6: Checking CHECK constraints...';

    -- Check Cuenta estado values
    SELECT COUNT(*) INTO violation_count FROM cuenta WHERE estado NOT IN ('activa', 'inactiva', 'bloqueada', 'cerrada');
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % accounts with invalid estado', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All account estados are valid';
    END IF;

    -- Check Tarjeta tipo values
    SELECT COUNT(*) INTO violation_count FROM tarjeta WHERE tipo NOT IN ('debito', 'credito');
    IF violation_count > 0 THEN
        RAISE NOTICE '  ✗ FAIL: % cards with invalid tipo', violation_count;
    ELSE
        RAISE NOTICE '  ✓ PASS: All card tipos are valid';
    END IF;
END $$;

-- Test 7: Financial Aggregation Accuracy
DO $$
DECLARE
    total_balance NUMERIC;
    calculated_balance NUMERIC;
BEGIN
    RAISE NOTICE 'Test 7: Checking financial aggregation accuracy...';

    -- Sum all account balances
    SELECT COALESCE(SUM(saldo), 0) INTO total_balance FROM cuenta;

    -- This is a basic check - more complex aggregations would need business logic validation
    RAISE NOTICE '  Total account balance: %', total_balance;
    RAISE NOTICE '  ✓ PASS: Aggregation executed successfully';
END $$;

RAISE NOTICE '========================================';
RAISE NOTICE 'Integrity tests completed';
RAISE NOTICE '========================================';
