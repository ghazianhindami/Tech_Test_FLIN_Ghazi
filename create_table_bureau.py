from google.cloud import bigquery

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "bureau"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

schema = [
    bigquery.SchemaField(
        "payment_id", "STRING", mode="REQUIRED"
    ),
    bigquery.SchemaField(
        "paid_at_utc", "DATE", mode="NULLABLE"
    ),
    bigquery.SchemaField(
        "status", "STRING", mode="NULLABLE"
    ),
    bigquery.SchemaField(
        "ingested_at", "STRING", mode="NULLABLE"
    )

]

table = bigquery.Table(
    table_ref,
    schema=schema
)

truetable = client.create_table(
    table,
    exists_ok=True
)

print(f"Table ready: {truetable.full_table_id}")