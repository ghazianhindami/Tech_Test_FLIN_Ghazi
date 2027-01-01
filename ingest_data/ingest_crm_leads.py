import pandas as pd
from google.cloud import bigquery
from datetime import datetime

client = bigquery.Client()

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "crm_leads"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

def normalize_datetime(value, country):

    if pd.isna(value):
        return pd.NaT

    country = str(country).strip().upper()

    timezone = timezone_mapping.get(country)

    if timezone is None:
        raise ValueError(f"Unknown country: {country}")

    value = str(value).strip()

    if "/" in value:
        timestamp = pd.to_datetime(
            value,
            format="%d/%m/%Y %H:%M"
        )
    else:
        timestamp = pd.Timestamp(value)

    # Tanggal tanpa timezone
    if timestamp.tzinfo is None:
        timestamp = timestamp.tz_localize(timezone)

    # Standardisasi ke UTC
    return timestamp.tz_convert("UTC")

timezone_mapping = {
    'ID': "Asia/Jakarta",
    'PH': "Asia/Manila"
}

country_mapping = {
    'ID': 'ID',
    'PH': 'PH',
    'PHL': 'PH',
    'INDONESIA': 'ID',
    'INA': 'ID',
    'PHILIPPINES': 'PH',
    'IDN': 'ID'
}

df = pd.read_csv("./data/crm_leads.csv")
df['country'] = (df['country']
                 .str.upper()
                 .str.strip()
                 .map(country_mapping))
df['created_at'] = df.apply(lambda row: normalize_datetime(row['created_at'], row['country']), axis=1)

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