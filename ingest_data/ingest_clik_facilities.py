import pandas as pd
from google.cloud import bigquery
from datetime import datetime

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "clik_facilities"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

clik_json = pd.read_json("data/bureau/clik_responses.jsonl", lines=True)

df_facilities = (
    clik_json[["request_id", "facilities"]]
    .explode("facilities")
    .dropna(subset=["facilities"])
    .reset_index(drop=True)
)

df_facilities["facility_index"] = (
    df_facilities
    .groupby("request_id")
    .cumcount()
)

df = pd.concat(
    [
        df_facilities.drop(columns=["facilities"]),
        pd.json_normalize(df_facilities["facilities"])
    ],
    axis=1
)

df['opened'] = pd.to_datetime(df['opened'], errors='coerce').dt.date

# Get existing schema
table = client.get_table(table_ref)

# Validate columns
schema_columns = [field.name for field in table.schema]

if set(df.columns) != set(schema_columns):
    print(f"Schema mismatch: {set(df.columns)} != {set(schema_columns)}")
    # raise ValueError("Schema mismatch")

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