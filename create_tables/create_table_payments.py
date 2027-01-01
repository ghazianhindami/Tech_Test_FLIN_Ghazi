from google.cloud import bigquery

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "payments"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

schema = [
    bigquery.SchemaField(
        "payment_id", "STRING", mode="REQUIRED", description="Unique identifier for the payment"
    ),

    bigquery.SchemaField(
        "loan_id", "STRING", mode="NULLABLE", description="Unique identifier for the loan associated with the payment"
    ),
    bigquery.SchemaField(
        "paid_at_utc", "DATETIME", mode="NULLABLE", description="Timestamp of when the payment was made in UTC"
    ),
    bigquery.SchemaField(
        "amount", "INT64", mode="NULLABLE", description="Amount of the payment"
    ),

    bigquery.SchemaField(
        "currency", "STRING", mode="NULLABLE", description="Currency of the payment ['IDR', 'PHP']"
    ),

    bigquery.SchemaField(
        "channel", "STRING", mode="NULLABLE", description="Method used for the payment ['OVO', 'VA_BCA', 'GOPAY', 'INDOMARET', 'VA_MANDIRI', 'GCASH', 'BANK_TRANSFER', '7ELEVEN']"
    ),

    bigquery.SchemaField(
            "status", "STRING", mode="NULLABLE", description="Current status of the payment ['SUCCESS', 'REVERSAL']"
    ),

       bigquery.SchemaField(
            "reversal_of", "STRING", mode="NULLABLE", description="If the payment is a reversal, this field contains the payment_id of the original payment"
    ), 

    bigquery.SchemaField(
        "ingested_at", "DATETIME", mode="NULLABLE", description="Timestamp of when the payment was ingested"  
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