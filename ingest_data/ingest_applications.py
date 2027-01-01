import pandas as pd
from google.cloud import bigquery
from datetime import datetime

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "applications"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

df = pd.read_csv("./data/applications.csv")

df['applied_at'] = pd.to_datetime(df['applied_at'], errors='coerce')
df['decision_at'] = pd.to_datetime(df['decision_at'], errors='coerce')
df['last_status_updated_at'] = pd.to_datetime(df['last_status_updated_at'], errors='coerce')

# Get existing schema
table = client.get_table(table_ref)

# Validate columns
schema_columns = [field.name for field in table.schema]

if set(df.columns) != set(schema_columns):
    raise ValueError("Schema mismatch")

df = df[schema_columns]

# Load configuration
job_config = bigquery.LoadJobConfig(
    schema=table.schema,
    write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE
)

# Load
job = client.load_table_from_dataframe(
    df,
    table_ref,
    job_config=job_config
)

job.result()

# Validate result
if job.output_rows != len(df):
    raise ValueError("Row count mismatch")

print(f"Successfully loaded {job.output_rows} rows")

if __name__ == "__main__":
    print(table_ref)