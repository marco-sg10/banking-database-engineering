#!/usr/bin/env python3
"""
Performance Benchmarking Script
Automates query performance testing with and without indexes
Based on methodology from Hito II
"""

import os
import psycopg2
import time
import csv
from dotenv import load_dotenv
from statistics import mean, stdev

# Load environment variables
load_dotenv()

# Database configuration
DB_HOST = os.getenv('DB_HOST', 'localhost')
DB_PORT = os.getenv('DB_PORT', '5432')
DB_NAME = os.getenv('DB_NAME', 'banking_db')
DB_USER = os.getenv('DB_USER', 'postgres')
DB_PASSWORD = os.getenv('DB_PASSWORD', 'postgres')

# Benchmark configuration
NUM_RUNS = 5  # Number of executions per query (first is warm-up)
WARMUP_RUNS = 1


def get_connection():
    """Create database connection"""
    return psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        database=DB_NAME,
        user=DB_USER,
        password=DB_PASSWORD
    )


def update_statistics(conn):
    """Update PostgreSQL statistics"""
    with conn.cursor() as cur:
        cur.execute("VACUUM ANALYZE")
    conn.commit()
    print("✓ Statistics updated (VACUUM ANALYZE)")


def drop_secondary_indexes(conn):
    """Drop all secondary indexes (keep only PKs and FKs)"""
    with conn.cursor() as cur:
        indexes = [
            'idx_transaccion_cuenta_fecha',
            'idx_cuenta_cliente',
            'idx_prestamo_fecha_fin',
            'idx_prestamo_cliente',
            'idx_prestamo_fecha_inicio',
            'idx_tarjeta_cuenta'
        ]
        for idx in indexes:
            cur.execute(f"DROP INDEX IF EXISTS {idx}")
    conn.commit()
    print("✓ Secondary indexes dropped")


def create_all_indexes(conn):
    """Create all optimization indexes"""
    with conn.cursor() as cur:
        # Query 1 indexes
        cur.execute("CREATE INDEX IF NOT EXISTS idx_transaccion_cuenta_fecha ON Transaccion (cuenta_id, fecha)")
        cur.execute("CREATE INDEX IF NOT EXISTS idx_cuenta_cliente ON Cuenta (cliente_id)")

        # Query 2 indexes
        cur.execute("CREATE INDEX IF NOT EXISTS idx_prestamo_fecha_fin ON Prestamo (fecha_fin)")
        cur.execute("CREATE INDEX IF NOT EXISTS idx_prestamo_cliente ON Prestamo (cliente_id)")

        # Query 3 indexes
        cur.execute("CREATE INDEX IF NOT EXISTS idx_prestamo_fecha_inicio ON Prestamo (fecha_inicio)")

        # Query 4 indexes
        cur.execute("CREATE INDEX IF NOT EXISTS idx_tarjeta_cuenta ON Tarjeta (cuenta_id)")

    conn.commit()
    print("✓ All indexes created")


def load_query(query_file):
    """Load SQL query from file"""
    with open(query_file, 'r') as f:
        return f.read()


def execute_query(conn, query):
    """Execute query and return execution time"""
    with conn.cursor() as cur:
        start_time = time.time()
        cur.execute(query)
        # Fetch results to ensure complete execution
        cur.fetchall()
        end_time = time.time()
    return (end_time - start_time) * 1000  # Return time in milliseconds


def benchmark_query(conn, query_name, query_file):
    """Benchmark a single query"""
    query = load_query(query_file)
    times_without_index = []
    times_with_index = []

    print(f"\n{'='*60}")
    print(f"Benchmarking: {query_name}")
    print(f"{'='*60}")

    # Benchmark without indexes
    print("\n[WITHOUT INDEXES]")
    for i in range(NUM_RUNS):
        if i < WARMUP_RUNS:
            print(f"  Run {i+1}/{NUM_RUNS} (warm-up)...")
            execute_query(conn, query)
        else:
            print(f"  Run {i+1}/{NUM_RUNS}...", end=' ')
            elapsed = execute_query(conn, query)
            times_without_index.append(elapsed)
            print(f"{elapsed:.2f} ms")

    # Create indexes
    print("\n[CREATING INDEXES]")
    create_all_indexes(conn)
    update_statistics(conn)

    # Benchmark with indexes
    print("\n[WITH INDEXES]")
    for i in range(NUM_RUNS):
        if i < WARMUP_RUNS:
            print(f"  Run {i+1}/{NUM_RUNS} (warm-up)...")
            execute_query(conn, query)
        else:
            print(f"  Run {i+1}/{NUM_RUNS}...", end=' ')
            elapsed = execute_query(conn, query)
            times_with_index.append(elapsed)
            print(f"{elapsed:.2f} ms")

    # Calculate statistics
    avg_without = mean(times_without_index)
    avg_with = mean(times_with_index)
    std_without = stdev(times_without_index) if len(times_without_index) > 1 else 0
    std_with = stdev(times_with_index) if len(times_with_index) > 1 else 0
    improvement = ((avg_without - avg_with) / avg_without) * 100

    print(f"\n[RESULTS]")
    print(f"  Without indexes: {avg_without:.2f} ± {std_without:.2f} ms")
    print(f"  With indexes:    {avg_with:.2f} ± {std_with:.2f} ms")
    print(f"  Improvement:    {improvement:.2f}%")

    return {
        'query': query_name,
        'avg_without_ms': avg_without,
        'std_without_ms': std_without,
        'avg_with_ms': avg_with,
        'std_with_ms': std_with,
        'improvement_percent': improvement
    }


def run_benchmarks(conn):
    """Run all benchmarks"""
    results = []

    # Define queries
    queries = [
        ('Query 1 - High-Value Customers', 'queries/query1_original.sql'),
        ('Query 2 - Loan Analysis', 'queries/query2_original.sql'),
        ('Query 3 - Default Risk Assessment', 'queries/query3_original.sql'),
        ('Query 4 - Financial Dashboard', 'queries/query4_original.sql')
    ]

    # Drop indexes for baseline
    print("\n" + "="*60)
    print("DROPPING SECONDARY INDEXES FOR BASELINE")
    print("="*60)
    drop_secondary_indexes(conn)
    update_statistics(conn)

    # Run benchmarks
    for query_name, query_file in queries:
        if os.path.exists(query_file):
            result = benchmark_query(conn, query_name, query_file)
            results.append(result)
        else:
            print(f"\n✗ Query file not found: {query_file}")

    return results


def save_results(results, output_file='benchmarks/results.csv'):
    """Save benchmark results to CSV"""
    with open(output_file, 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=[
            'query', 'avg_without_ms', 'std_without_ms',
            'avg_with_ms', 'std_with_ms', 'improvement_percent'
        ])
        writer.writeheader()
        writer.writerows(results)
    print(f"\n✓ Results saved to {output_file}")


def main():
    """Main execution function"""
    print("="*60)
    print("Banking Database - Performance Benchmarking")
    print("="*60)
    print(f"\nDatabase: {DB_NAME}@{DB_HOST}:{DB_PORT}")
    print(f"Runs per query: {NUM_RUNS} (first {WARMUP_RUNS} warm-up)")

    try:
        # Connect to database
        print(f"\nConnecting to database...")
        conn = get_connection()
        print("✓ Connected successfully")

        # Run benchmarks
        results = run_benchmarks(conn)

        # Save results
        if results:
            save_results(results)

            # Print summary
            print("\n" + "="*60)
            print("SUMMARY")
            print("="*60)
            for r in results:
                print(f"\n{r['query']}:")
                print(f"  Improvement: {r['improvement_percent']:.2f}%")

        # Close connection
        conn.close()
        print("\n✓ Benchmarking completed successfully")

    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise


if __name__ == "__main__":
    main()
