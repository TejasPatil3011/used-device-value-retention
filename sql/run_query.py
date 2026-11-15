"""
Script: run_query.py
Purpose: Execute SQL queries from a given .sql file against data/used_devices.db.
         Queries in the .sql file are separated by a line containing only '---'.
         Prints each result as a clean, readable table.
"""

import sys
import re
from pathlib import Path
import sqlite3
import pandas as pd

def run_sql_file(sql_file_path: str, db_path: str = None):
    # WHY: Locate SQL file and determine project root
    file_path = Path(sql_file_path).resolve()
    if not file_path.exists():
        print(f"Error: SQL file not found at {file_path}")
        sys.exit(1)

    # WHY: Determine database path relative to project root or current working directory
    if db_path is None:
        # Check standard locations
        base_dir = file_path.parent.parent
        default_db = base_dir / "data" / "used_devices.db"
        if default_db.exists():
            db_path = default_db
        else:
            db_path = Path("data/used_devices.db").resolve()

    if not Path(db_path).exists():
        print(f"Error: Database file not found at {db_path}")
        sys.exit(1)

    print(f"=" * 80)
    print(f"Running SQL File: {file_path.name}")
    print(f"Database:         {db_path}")
    print(f"=" * 80)

    # WHY: Read file content
    with open(file_path, "r", encoding="utf-8") as f:
        content = f.read()

    # WHY: Split queries on lines containing only '---' (with optional whitespace)
    query_blocks = re.split(r"(?m)^---\s*$", content)

    # WHY: Open SQLite connection with row formatting via pandas
    conn = sqlite3.connect(str(db_path))

    query_count = 0
    for idx, block in enumerate(query_blocks, start=1):
        cleaned_block = block.strip()
        if not cleaned_block:
            continue

        query_count += 1
        print(f"\n>>> Query #{query_count}:")

        # WHY: Extract comments to display query description/business question
        lines = cleaned_block.split("\n")
        comments = [l.strip() for l in lines if l.strip().startswith("--")]
        for comment in comments:
            print(f"    {comment}")

        try:
            # WHY: Execute query using pandas to fetch tabular results cleanly
            df = pd.read_sql_query(cleaned_block, conn)
            print("-" * 80)
            if df.empty:
                print("    (0 rows returned)")
            else:
                # Format floating point numbers nicely for console display
                pd.set_option('display.max_columns', None)
                pd.set_option('display.width', 1000)
                formatted_str = df.to_string(index=False)
                print(formatted_str)
                print(f"\n    [Rows returned: {len(df)}]")
            print("-" * 80)
        except Exception as e:
            print(f"Error executing query #{query_count}:\n{e}")
            print("Query text:")
            print(cleaned_block)

    conn.close()
    print(f"\nCompleted execution of {query_count} queries from {file_path.name}.\n")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python sql/run_query.py <path_to_sql_file> [path_to_db]")
        sys.exit(1)

    sql_path = sys.argv[1]
    database_path = sys.argv[2] if len(sys.argv) > 2 else None
    run_sql_file(sql_path, database_path)
