""" 
This script connects to the DuckDB database created by dbt, queries the output table, and saves individual CSV files for each product code in the specified output directory.
"""

import duckdb
import pandas as pd
from pathlib import Path

# Database connection
db_path = "pricing_challenge/target/pricing.duckdb"
conn = duckdb.connect(db_path)

# Query the output table from dbt
df = conn.sql("SELECT * FROM out_price_list").to_df()
conn.close()

# Create output directory if it doesn't exist
output_dir = Path("data/output")
output_dir.mkdir(parents=True, exist_ok=True)

# Get unique product codes and save individual CSV files
for product_code in df['product_code'].unique():
    filtered_df = df[df['product_code'] == product_code].copy()
    filtered_df = filtered_df.drop(columns=['product_code', 'energy_type'])
    filename = output_dir / f"{product_code}.csv"
    filtered_df.to_csv(filename, index=False)
    print(f"Saved {filename}")