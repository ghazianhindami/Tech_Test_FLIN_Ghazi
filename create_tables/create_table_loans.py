from google.cloud import bigquery

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "loans"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

schema = [
    bigquery.SchemaField(
        "loan_id", "STRING", mode="REQUIRED", description="Unique identifier for the loan"
    ),
    bigquery.SchemaField(
        "app_id", "STRING", mode="NULLABLE" , description="Application ID associated with the loan"
    ),
    bigquery.SchemaField(
        "country", "STRING", mode="NULLABLE" , description="Country where the loan was issued [']"
    ),
    bigquery.SchemaField(
        "currency", "STRING", mode="NULLABLE" , description="Currency in which the loan is denominated"
    ),
    bigquery.SchemaField(
        "disbursed_at", "DATE", mode="NULLABLE" , description="Date when the loan was disbursed"
    ),
    bigquery.SchemaField(
        "principal", "INTEGER", mode="NULLABLE" , description="Principal amount of the loan"
    ),

    bigquery.SchemaField(
        "tenor_months", "INTEGER", mode="NULLABLE" , description="Tenor of the loan in months"
    ),
    
    bigquery.SchemaField(
        "monthly_rate", "FLOAT", mode="NULLABLE" , description="Monthly interest rate for the loan"
    ),

    bigquery.SchemaField(
        "installment", "INTEGER", mode="NULLABLE" , description="Monthly installment amount for the loan"
    ),

    bigquery.SchemaField(
        "first_due_date", "DATE", mode="NULLABLE" , description="Date of the first installment due for the loan"
    ),  

    bigquery.SchemaField(
        "settlement_mode", "STRING", mode="NULLABLE" , description="Mode of settlement for the loan"
    ),

    bigquery.SchemaField(
        "lms_source", "STRING", mode="NULLABLE" , description="Source of the loan data in the LMS ['RAHI' 'FINFRA']"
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