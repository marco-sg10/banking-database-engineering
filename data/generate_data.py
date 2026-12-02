#!/usr/bin/env python3
"""
Data Generation Script for Banking Database
Based on original SQL script from Hito II
Converted to Python with environment variables
"""

import os
import psycopg2
from psycopg2 import sql
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Database configuration from environment variables
DB_HOST = os.getenv('DB_HOST', 'localhost')
DB_PORT = os.getenv('DB_PORT', '5432')
DB_NAME = os.getenv('DB_NAME', 'banking_db')
DB_USER = os.getenv('DB_USER', 'postgres')
DB_PASSWORD = os.getenv('DB_PASSWORD', 'postgres')

# Data generation configuration
NUM_CUSTOMERS = int(os.getenv('NUM_CUSTOMERS', '1000'))
SEED = os.getenv('SEED', None)


def get_connection():
    """Create database connection using environment variables"""
    return psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        database=DB_NAME,
        user=DB_USER,
        password=DB_PASSWORD
    )


def setup_functions(conn):
    """Create auxiliary functions for data generation"""
    with conn.cursor() as cur:
        # Drop existing functions
        cur.execute("DROP FUNCTION IF EXISTS random_text(INT)")
        cur.execute("DROP FUNCTION IF EXISTS random_estado()")
        cur.execute("DROP FUNCTION IF EXISTS random_tipo_cuenta()")
        cur.execute("DROP FUNCTION IF EXISTS random_tipo_prestamo()")

        # Create random_text function
        cur.execute("""
            CREATE OR REPLACE FUNCTION random_text(len INT)
            RETURNS TEXT AS $$
            SELECT SUBSTRING(
                md5( (clock_timestamp()::text) || random()::text )
                FROM 1 FOR len
            );
            $$ LANGUAGE SQL IMMUTABLE;
        """)

        # Create random_estado function
        cur.execute("""
            CREATE OR REPLACE FUNCTION random_estado()
            RETURNS TEXT AS $$
            SELECT (ARRAY['activa','inactiva','bloqueada','cerrada'])[floor(random()*4)+1];
            $$ LANGUAGE SQL IMMUTABLE;
        """)

        # Create random_tipo_cuenta function
        cur.execute("""
            CREATE OR REPLACE FUNCTION random_tipo_cuenta()
            RETURNS TEXT AS $$
            SELECT (ARRAY['ahorro','corriente','plazo fijo'])[floor(random()*3)+1];
            $$ LANGUAGE SQL IMMUTABLE;
        """)

        # Create random_tipo_prestamo function
        cur.execute("""
            CREATE OR REPLACE FUNCTION random_tipo_prestamo()
            RETURNS TEXT AS $$
            SELECT (ARRAY['hipotecario','vehicular','personal'])[floor(random()*3)+1];
            $$ LANGUAGE SQL IMMUTABLE;
        """)

    conn.commit()
    print("✓ Auxiliary functions created")


def truncate_tables(conn):
    """Truncate all tables and restart identity"""
    with conn.cursor() as cur:
        cur.execute("""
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
        """)
    conn.commit()
    print("✓ Tables truncated")


def generate_data(conn, n):
    """Generate synthetic data for n customers"""
    print(f"\nGenerating data for {n} customers...")

    with conn.cursor() as cur:
        # Insert customers
        print(f"  Inserting {n} customers...")
        cur.execute("""
            INSERT INTO public.cliente (dni, nombre, apellido, email, telefono, direccion)
            SELECT
                LPAD((10000000 + s)::text, 8, '0'),
                random_text(8),
                random_text(10),
                'user' || s::text || '@gmail.com',
                '9' || LPAD(s::text, 8, '0'),
                random_text(20)
            FROM generate_series(1, %s) s;
        """, (n,))

        # Insert accounts
        print("  Inserting accounts...")
        cur.execute("""
            INSERT INTO public.cuenta (cliente_id, tipo, saldo, fecha_apertura, estado)
            SELECT
                cliente_id,
                random_tipo_cuenta(),
                ROUND((random() * 30000)::numeric, 2),
                NOW() - ((cliente_id % 1500) || ' days')::interval,
                random_estado()
            FROM public.cliente c,
            LATERAL generate_series(1,2);
        """)

        # Insert loans
        print("  Inserting loans...")
        cur.execute("""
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
            WHERE cliente_id % 10 < 3;
        """)

        # Insert transactions
        print("  Inserting transactions...")
        cur.execute("""
            INSERT INTO public.transaccion (cuenta_id, fecha, monto, descripcion)
            SELECT
                cuenta_id,
                NOW() - ((cuenta_id % 720) || ' hours')::interval,
                ((cuenta_id % 2000) + 10)::numeric,
                'tx_' || cuenta_id
            FROM public.cuenta,
            LATERAL generate_series(1,5);
        """)

        # Insert deposits
        print("  Inserting deposits...")
        cur.execute("""
            INSERT INTO public.deposito (transaccion_id, canal, ubicacion)
            SELECT transaccion_id, 'app', 'ub_' || transaccion_id
            FROM public.transaccion
            WHERE transaccion_id % 3 = 0;
        """)

        # Insert withdrawals
        print("  Inserting withdrawals...")
        cur.execute("""
            INSERT INTO public.retiro (transaccion_id, canal, ubicacion)
            SELECT transaccion_id, 'cajero', 'ub_' || transaccion_id
            FROM public.transaccion
            WHERE transaccion_id % 3 = 1;
        """)

        # Insert transfers
        print("  Inserting transfers...")
        cur.execute("""
            INSERT INTO public.transferencia (transaccion_id, cuenta_destino)
            SELECT
                t.transaccion_id,
                ((t.transaccion_id % (SELECT MAX(cuenta_id) FROM cuenta)) + 1)
            FROM public.transaccion t
            WHERE t.transaccion_id % 3 = 2;
        """)

        # Insert loan disbursements
        print("  Inserting loan disbursements...")
        cur.execute("""
            INSERT INTO public.desembolso_prestamo (transaccion_id, prestamo_id)
            SELECT
                t.transaccion_id,
                ((t.transaccion_id % (SELECT MAX(prestamo_id) FROM prestamo WHERE prestamo_id IS NOT NULL)) + 1)
            FROM public.transaccion t
            WHERE t.transaccion_id % 7 = 0
            AND EXISTS (SELECT 1 FROM prestamo WHERE prestamo_id IS NOT NULL);
        """)

        # Insert loan payments
        print("  Inserting loan payments...")
        cur.execute("""
            INSERT INTO public.pago_prestamo (transaccion_id, prestamo_id, numero_cuota, tipo, saldo_restante, interes_pagado, capital_pagado)
            SELECT
                t.transaccion_id,
                ((t.transaccion_id % (SELECT MAX(prestamo_id) FROM prestamo WHERE prestamo_id IS NOT NULL)) + 1),
                (t.transaccion_id % 36) + 1,
                (ARRAY['cuota','abono','pago_total'])[((t.transaccion_id % 3) + 1)],
                ROUND(((t.transaccion_id % 10000) + 100)::numeric, 2),
                ROUND(((t.transaccion_id % 500) + 50)::numeric, 2),
                ROUND(((t.transaccion_id % 1000) + 100)::numeric, 2)
            FROM public.transaccion t
            WHERE t.transaccion_id % 7 = 1
            AND EXISTS (SELECT 1 FROM prestamo WHERE prestamo_id IS NOT NULL);
        """)

        # Insert cards
        print("  Inserting cards...")
        cur.execute("""
            INSERT INTO public.tarjeta
            (tarjeta_id, cuenta_id, numero_tarjeta, tipo,
             fecha_emision, fecha_vencimiento, estado, limite_credito)
            SELECT
                cuenta_id,
                cuenta_id,
                LPAD(cuenta_id::text, 16, '0'),
                (ARRAY['debito','credito'])[(cuenta_id % 2) + 1],
                NOW() - ((cuenta_id % 1500) || ' days')::interval,
                NOW() + ((cuenta_id % 1500) || ' days')::interval,
                'activa',
                ((cuenta_id % 20000) + 500)::numeric
            FROM public.cuenta;
        """)

    conn.commit()
    print(f"✓ Data generation completed for {n} customers")


def get_record_counts(conn):
    """Get record counts for all tables"""
    with conn.cursor() as cur:
        cur.execute("""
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
        """)

        print("\nRecord counts:")
        for row in cur.fetchall():
            print(f"  {row[0]:20s}: {row[1]}")


def main():
    """Main execution function"""
    print("=" * 60)
    print("Banking Database - Data Generation")
    print("=" * 60)

    try:
        # Connect to database
        print(f"\nConnecting to database: {DB_NAME}@{DB_HOST}:{DB_PORT}")
        conn = get_connection()
        print("✓ Connected successfully")

        # Setup functions
        setup_functions(conn)

        # Truncate tables
        truncate_tables(conn)

        # Generate data
        generate_data(conn, NUM_CUSTOMERS)

        # Get record counts
        get_record_counts(conn)

        # Close connection
        conn.close()
        print("\n✓ Data generation completed successfully")

    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise


if __name__ == "__main__":
    main()
