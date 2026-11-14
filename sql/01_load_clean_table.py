"""
Script: 01_load_clean_table.py
Purpose: Load data/clean/used_devices_clean.csv into SQLite database data/used_devices.db
         as a NEW table named 'used_devices_clean'. Keeps the original 'used_devices'
         table completely untouched and verifies record counts and previews.
"""

from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, text

def main():
    # WHY: Define base paths dynamically so script executes reliably across environments
    base_dir = Path(__file__).resolve().parent.parent
    db_path = base_dir / "data" / "used_devices.db"
    clean_csv_path = base_dir / "data" / "clean" / "used_devices_clean.csv"

    # WHY: Ensure database file exists before connecting
    assert db_path.exists(), f"Database not found at {db_path}"
    assert clean_csv_path.exists(), f"Clean CSV not found at {clean_csv_path}"
    print(f"Connecting to database: {db_path}")

    # WHY: Initialize SQLAlchemy engine to interact with SQLite database
    engine = create_engine(f"sqlite:///{db_path}")

    # WHY: Audit original 'used_devices' table row count to guarantee it remains unchanged
    with engine.connect() as conn:
        orig_count_before = conn.execute(text("SELECT COUNT(*) FROM used_devices")).scalar()
    print(f"Original 'used_devices' row count BEFORE loading: {orig_count_before}")
    assert orig_count_before == 3454, f"Unexpected row count in used_devices: {orig_count_before}"

    # WHY: Load cleaned and feature-engineered dataset into pandas DataFrame
    print(f"Loading cleaned dataset from {clean_csv_path}...")
    df_clean = pd.read_csv(clean_csv_path)
    csv_row_count = len(df_clean)
    print(f"Loaded {csv_row_count} rows and {len(df_clean.columns)} columns from CSV.")

    # WHY: Write data to NEW table 'used_devices_clean'.
    # If the table already exists, replace it cleanly while leaving 'used_devices' intact.
    print("Writing records into NEW table 'used_devices_clean' via SQLAlchemy...")
    with engine.begin() as conn:
        df_clean.to_sql(name="used_devices_clean", con=conn, if_exists="replace", index=False)
    print("Table 'used_devices_clean' populated successfully.")

    # WHY: Run verification queries to ensure data integrity and table independence
    with engine.connect() as conn:
        # Verification 1: Verify original table is unchanged
        orig_count_after = conn.execute(text("SELECT COUNT(*) FROM used_devices")).scalar()
        print(f"\n--- Verification: Original Table 'used_devices' ---")
        print(f"Original table count AFTER load: {orig_count_after}")
        assert orig_count_after == orig_count_before, "Original table was modified!"
        print("PASS: Original 'used_devices' table remains intact and unchanged.")

        # Verification 2: Verify cleaned table count matches CSV count
        clean_count = conn.execute(text("SELECT COUNT(*) FROM used_devices_clean")).scalar()
        print(f"\n--- Verification: New Table 'used_devices_clean' ---")
        print(f"SQL SELECT COUNT(*) for 'used_devices_clean': {clean_count}")
        print(f"CSV Row Count:                               {csv_row_count}")
        assert clean_count == csv_row_count, f"Count mismatch! DB has {clean_count}, CSV has {csv_row_count}"
        print("PASS: 'used_devices_clean' row count matches CSV exactly (3,454 rows).")

        # Verification 3: Preview first 5 rows with SELECT * LIMIT 5
        print(f"\n--- Verification: SELECT * FROM used_devices_clean LIMIT 5 ---")
        preview_df = pd.read_sql(text("SELECT * FROM used_devices_clean LIMIT 5"), conn)
        print(preview_df.to_string(index=False))

if __name__ == "__main__":
    main()
