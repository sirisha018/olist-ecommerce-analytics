"""
Olist E-Commerce Data Loader
Loads all 9 CSV files into PostgreSQL olist_analytics database
"""

import os
import pandas as pd
from sqlalchemy import create_engine
import time

# ====== CONFIGURATION ======
# UPDATE THIS LINE with your PostgreSQL password
DB_PASSWORD = "postgres"

# Connection settings (don't change unless needed)
DB_HOST = "localhost"
DB_PORT = "5433"  # your port
DB_NAME = "olist_analytics"
DB_USER = "postgres"

# Path to your CSV files
DATA_FOLDER = r"C:\Users\siris\OneDrive\Documents\olist_project\data"

# Mapping: CSV filename -> table name in PostgreSQL
FILES_TO_LOAD = {
    "olist_customers_dataset.csv":          "customers",
    "olist_orders_dataset.csv":             "orders",
    "olist_order_items_dataset.csv":        "order_items",
    "olist_order_payments_dataset.csv":     "order_payments",
    "olist_order_reviews_dataset.csv":      "order_reviews",
    "olist_products_dataset.csv":           "products",
    "olist_sellers_dataset.csv":            "sellers",
    "olist_geolocation_dataset.csv":        "geolocation",
    "product_category_name_translation.csv": "product_category_translation",
}

# ====== MAIN ======
def main():
    print("=" * 60)
    print("Olist Data Loader")
    print("=" * 60)

    # Connect to PostgreSQL
    connection_string = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
    print(f"\nConnecting to PostgreSQL at {DB_HOST}:{DB_PORT}/{DB_NAME}...")

    try:
        engine = create_engine(connection_string)
        # Test connection
        with engine.connect() as conn:
            print("✓ Connected successfully!\n")
    except Exception as e:
        print(f"✗ Connection FAILED: {e}")
        print("\nCheck: password correct? port correct? database exists?")
        return

    # Load each file
    total_rows = 0
    for csv_file, table_name in FILES_TO_LOAD.items():
        path = os.path.join(DATA_FOLDER, csv_file)

        if not os.path.exists(path):
            print(f"✗ MISSING: {csv_file}")
            continue

        print(f"Loading {csv_file} -> table '{table_name}'...")
        start = time.time()

        try:
            df = pd.read_csv(path)
            df.to_sql(table_name, engine, if_exists="replace", index=False, method="multi", chunksize=1000)
            rows = len(df)
            total_rows += rows
            elapsed = time.time() - start
            print(f"  ✓ {rows:,} rows loaded in {elapsed:.1f}s")
        except Exception as e:
            print(f"  ✗ ERROR: {e}")

    print("\n" + "=" * 60)
    print(f"DONE. Total rows loaded: {total_rows:,}")
    print("=" * 60)

if __name__ == "__main__":
    main()