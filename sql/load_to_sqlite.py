"""
Script: load_to_sqlite.py
Purpose: Create database table from sql/00_create_table.sql and load cleaned
         data/clean/used_devices_v1.csv into SQLite database data/used_devices.db
         using SQLAlchemy. Verify record count and preview first 5 rows.
"""

from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, text

def main():
    # Define project directory paths
    base_dir = Path(__file__).resolve().parent.parent
    db_path = base_dir / "data" / "used_devices.db"
    sql_schema_path = base_dir / "sql" / "00_create_table.sql"
    clean_csv_path = base_dir / "data" / "clean" / "used_devices_v1.csv"

    # Step 1: Ensure data directory exists
    db_path.parent.mkdir(parents=True, exist_ok=True)
    print(f"Database location: {db_path}")

    # Step 2: Initialize SQLAlchemy engine for SQLite database
    engine = create_engine(f"sqlite:///{db_path}")

    # Step 3: Execute SQL schema to create the table
    print(f"Reading and executing table schema from {sql_schema_path}...")
    with open(sql_schema_path, "r", encoding="utf-8") as f:
        schema_sql = f.read()

    with engine.begin() as conn:
        # SQLite executes each statement; schema contains DROP and CREATE
        for statement in schema_sql.split(";"):
            cleaned_stmt = statement.strip()
            if cleaned_stmt:
                conn.execute(text(cleaned_stmt))
    print("Table 'used_devices' created successfully.")

    # Step 4: Load cleaned CSV data into pandas DataFrame
    print(f"Loading cleaned dataset from {clean_csv_path}...")
    df = pd.read_csv(clean_csv_path)
    csv_row_count = len(df)
    print(f"Cleaned CSV loaded with {csv_row_count} rows and {len(df.columns)} columns.")

    # Step 5: Append DataFrame records into SQLite 'used_devices' table
    print("Writing records to 'used_devices' table using SQLAlchemy...")
    df.to_sql(name="used_devices", con=engine, if_exists="append", index=False)
    print("Records written successfully.")

    # Step 6: Verification - SELECT COUNT(*)
    print("\n--- Verification: Record Count ---")
    with engine.connect() as conn:
        count_result = conn.execute(text("SELECT COUNT(*) FROM used_devices")).scalar()
        print(f"SQL SELECT COUNT(*): {count_result}")
        print(f"CSV Row Count:       {csv_row_count}")

        # Assert count matches
        assert count_result == csv_row_count, (
            f"Count mismatch! DB has {count_result}, CSV has {csv_row_count}"
        )
        print("PASS: Database row count exactly matches CSV row count!")

        # Step 7: Verification - SELECT * LIMIT 5
        print("\n--- Verification: SELECT * LIMIT 5 ---")
        preview_df = pd.read_sql(text("SELECT * FROM used_devices LIMIT 5"), conn)
        print(preview_df.to_string(index=False))

if __name__ == "__main__":
    main()
