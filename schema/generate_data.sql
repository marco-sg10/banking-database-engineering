-- Data Generation Script
-- Based on original script from Hito II
-- Fixed to include desembolso_prestamo and pago_prestamo tables
-- Fixed 100K scenario bug (line 175)

-- 1. AUXILIARY FUNCTIONS (OPTIMIZED)

-- Much faster than original random_text
CREATE OR REPLACE FUNCTION random_text(len INT)
RETURNS TEXT AS $$
SELECT SUBSTRING(
    md5( (clock_timestamp()::text) || random()::text )
    FROM 1 FOR len
);
$$ LANGUAGE SQL IMMUTABLE;

CREATE OR REPLACE FUNCTION random_estado()
RETURNS TEXT AS $$
SELECT (ARRAY['activa','inactiva','bloqueada','cerrada'])[floor(random()*4)+1];
$$ LANGUAGE SQL IMMUTABLE;

CREATE OR REPLACE FUNCTION random_tipo_cuenta()
RETURNS TEXT AS $$
SELECT (ARRAY['ahorro','corriente','plazo fijo'])[floor(random()*3)+1];
$$ LANGUAGE SQL IMMUTABLE;

CREATE OR REPLACE FUNCTION random_tipo_prestamo()
RETURNS TEXT AS $$
SELECT (ARRAY['hipotecario','vehicular','personal'])[floor(random()*3)+1];
$$ LANGUAGE SQL IMMUTABLE;

------------------------------------------------------------
-- 2. POPULATION PROCEDURE (OPTIMIZED)
------------------------------------------------------------

CREATE OR REPLACE PROCEDURE poblar(n BIGINT)
LANGUAGE plpgsql
AS $$
BEGIN

    --------------------------------------------------------
    RAISE NOTICE 'Inserting % customers...', n;

    INSERT INTO public.cliente (dni, nombre, apellido, email, telefono, direccion)
    SELECT
        LPAD((10000000 + s)::text, 8, '0'),
        random_text(8),
        random_text(10),
        'user' || s::text || '@gmail.com',   -- EMAIL 100% unique
        '9' || LPAD(s::text, 8, '0'),        -- Phone unique, faster
        random_text(20)
    FROM generate_series(1, n) s;


    --------------------------------------------------------
    RAISE NOTICE 'Inserting accounts...';

    INSERT INTO public.cuenta (cliente_id, tipo, saldo, fecha_apertura, estado)
    SELECT
        cliente_id,
        random_tipo_cuenta(),
        ROUND((random() * 30000)::numeric, 2),
        NOW() - ((cliente_id % 1500) || ' days')::interval,   -- WITHOUT random()
        random_estado()
    FROM public.cliente c,
    LATERAL generate_series(1,2);


    --------------------------------------------------------
    RAISE NOTICE 'Inserting loans...';

    INSERT INTO public.prestamo
    (cliente_id, tipo, monto, saldo_actual, tasa_interes,
     fecha_inicio, fecha_fin, cuotas, estado)
    SELECT
        cliente_id,
        random_tipo_prestamo(),
        ROUND((cliente_id % 50000 + 500)::numeric, 2),
        ROUND((cliente_id % 50000)::numeric, 2),
        ROUND(((cliente_id % 20) / 100.0)::numeric, 4),
        NOW() - ((cliente_id % 2000) || ' days')::interval,
        NOW() + ((cliente_id % 1000) || ' days')::interval,
        (cliente_id % 50) + 6,
        (ARRAY['vigente','cancelado','moroso'])[(cliente_id % 3) + 1]
    FROM public.cliente
    WHERE cliente_id % 10 < 3;   -- 30%


    --------------------------------------------------------
    RAISE NOTICE 'Inserting transactions...';

    INSERT INTO public.transaccion (cuenta_id, fecha, monto, descripcion)
    SELECT
        cuenta_id,
        NOW() - ((cuenta_id % 720) || ' hours')::interval,
        ((cuenta_id % 2000) + 10)::numeric,
        'tx_' || cuenta_id
    FROM public.cuenta,
    LATERAL generate_series(1,5);


    --------------------------------------------------------
    RAISE NOTICE 'Inserting deposits...';

    INSERT INTO public.deposito (transaccion_id, canal, ubicacion)
    SELECT transaccion_id, 'app', 'ub_' || transaccion_id
    FROM public.transaccion
    WHERE transaccion_id % 3 = 0;


    --------------------------------------------------------
    RAISE NOTICE 'Inserting withdrawals...';

    INSERT INTO public.retiro (transaccion_id, canal, ubicacion)
    SELECT transaccion_id, 'cajero', 'ub_' || transaccion_id
    FROM public.transaccion
    WHERE transaccion_id % 3 = 1;


    --------------------------------------------------------
    RAISE NOTICE 'Inserting transfers...';

    -- AVOID DISTINCT ON AND JOIN RANDOM() → NOW 100x FASTER
    INSERT INTO public.transferencia (transaccion_id, cuenta_destino)
    SELECT
        t.transaccion_id,
        ((t.transaccion_id % (SELECT MAX(cuenta_id) FROM cuenta)) + 1)
    FROM public.transaccion t
    WHERE t.transaccion_id % 3 = 2;


    --------------------------------------------------------
    RAISE NOTICE 'Inserting loan disbursements...';

    INSERT INTO public.desembolso_prestamo (transaccion_id, prestamo_id)
    SELECT
        t.transaccion_id,
        ((t.transaccion_id % (SELECT MAX(prestamo_id) FROM prestamo)) + 1)
    FROM public.transaccion t
    WHERE t.transaccion_id % 7 = 0   -- Some transactions are loan disbursements
    AND EXISTS (SELECT 1 FROM prestamo WHERE prestamo_id IS NOT NULL);


    --------------------------------------------------------
    RAISE NOTICE 'Inserting loan payments...';

    INSERT INTO public.pago_prestamo (transaccion_id, prestamo_id, numero_cuota, tipo, saldo_restante, interes_pagado, capital_pagado)
    SELECT
        t.transaccion_id,
        ((t.transaccion_id % (SELECT MAX(prestamo_id) FROM prestamo)) + 1),
        (t.transaccion_id % 36) + 1,
        (ARRAY['cuota','abono','pago_total'])[((t.transaccion_id % 3) + 1)],
        ROUND(((t.transaccion_id % 10000) + 100)::numeric, 2),
        ROUND(((t.transaccion_id % 500) + 50)::numeric, 2),
        ROUND(((t.transaccion_id % 1000) + 100)::numeric, 2)
    FROM public.transaccion t
    WHERE t.transaccion_id % 7 = 1   -- Some transactions are loan payments
    AND EXISTS (SELECT 1 FROM prestamo WHERE prestamo_id IS NOT NULL);


    --------------------------------------------------------
    RAISE NOTICE 'Inserting cards...';

    INSERT INTO public.tarjeta
    (tarjeta_id, cuenta_id, numero_tarjeta, tipo,
     fecha_emision, fecha_vencimiento, estado, limite_credito)
    SELECT
        cuenta_id,                     -- Unique PK without collision
        cuenta_id,
        LPAD(cuenta_id::text, 16, '0'),
        (ARRAY['debito','credito'])[(cuenta_id % 2) + 1],
        NOW() - ((cuenta_id % 1500) || ' days')::interval,
        NOW() + ((cuenta_id % 1500) || ' days')::interval,
        'activa',
        ((cuenta_id % 20000) + 500)::numeric
    FROM public.cuenta;

    ---------------------------------------------------------
    RAISE NOTICE '✔ Completed for % customers', n;

END;
$$;

-- CLEAN BEFORE EXECUTING

TRUNCATE TABLE
    public.tarjeta,
    public.transferencia,
    public.retiro,
    public.deposito,
    public.transaccion,
    public.prestamo,
    public.cuenta,
    public.cliente,
    public.desembolso_prestamo,
    public.pago_prestamo
RESTART IDENTITY CASCADE;

-- TO TEST 1K
-- CALL poblar(1000);

-- TEST PRODUCTION 10K
-- CALL poblar(10000);

-- TEST PRODUCTION 100K (FIXED - was 10000)
-- CALL poblar(100000);

-- FINAL (CAN REACH 1M)
-- CALL poblar(1000000);

-- Record counts
SELECT 'cliente', COUNT(*) FROM cliente UNION ALL
SELECT 'cuenta', COUNT(*) FROM cuenta UNION ALL
SELECT 'prestamo', COUNT(*) FROM prestamo UNION ALL
SELECT 'transaccion', COUNT(*) FROM transaccion UNION ALL
SELECT 'deposito', COUNT(*) FROM deposito UNION ALL
SELECT 'retiro', COUNT(*) FROM retiro UNION ALL
SELECT 'transferencia', COUNT(*) FROM transferencia UNION ALL
SELECT 'desembolso_prestamo', COUNT(*) FROM desembolso_prestamo UNION ALL
SELECT 'pago_prestamo', COUNT(*) FROM pago_prestamo UNION ALL
SELECT 'tarjeta', COUNT(*) FROM tarjeta;
