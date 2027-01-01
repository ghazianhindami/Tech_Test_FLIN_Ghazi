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

schema_clik_requests = [
    bigquery.SchemaField(
        "request_id", "STRING", mode="REQUIRED"
    ),
    bigquery.SchemaField(
        "app_id", "STRING", mode="NULLABLE"
    ),
    bigquery.SchemaField(
        "nik_hash", "STRING", mode="NULLABLE"
    ),
    bigquery.SchemaField(
        "pulled_at", "DATETIME", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "match_quality", "STRING", mode="NULLABLE"
    )

]

schema_clik_facilities = [
    bigquery.SchemaField(
        "request_id", "STRING", mode="REQUIRED"
    ),

    bigquery.SchemaField(
        "facility_index", "INT64", mode="REQUIRED"
    ),

    bigquery.SchemaField(
        "creditor_name", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "facility_type", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "outstanding", "FLOAT64", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "monthly_installment", "FLOAT64", mode="NULLABLE" 
    ),

    bigquery.SchemaField(
        "collectibility", "INTEGER", mode="NULLABLE" 
    ),

    bigquery.SchemaField(
        "dpd", "INT64", mode="NULLABLE" ,
    ),

    bigquery.SchemaField(
        "opened", "DATE", mode="NULLABLE"
    )
]

schema_afpi_p2 = [
    bigquery.SchemaField(
        "app_id", "STRING", mode="REQUIRED"
    ),

    bigquery.SchemaField(
        "nik_hash", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "platform_name", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "outstanding", "FLOAT64", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "dpd", "INT64", mode="NULLABLE",
    ),

    bigquery.SchemaField(
        "loan_date", "DATE", mode="NULLABLE"
    )
]

schema_cic_ph = [
    bigquery.SchemaField(
        "app_id", "STRING", mode="REQUIRED"
    ),

    bigquery.SchemaField(
        "subject_ref", "STRING", mode="NULLABLE" 
    ),

    bigquery.SchemaField(
        "provider", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "contract_type", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "outstanding_php", "FLOAT64", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "monthly_amortization", "FLOAT64", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "days_past_due", "INT64", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "contract_status", "STRING", mode="NULLABLE"
    )
]

schema_lender_master = [
    bigquery.SchemaField(
        "lender_id", "STRING", mode="REQUIRED"
    ),

    bigquery.SchemaField(
        "canonical_name", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "facility_type", "STRING", mode="NULLABLE"
    ),

    bigquery.SchemaField(
        "known_aliases", "STRING", mode="REPEATED" 
    ),

    bigquery.SchemaField(
        "afpi_platform_name", "STRING", mode="NULLABLE"
    )
]

table_mapping = {
    "clik_requests": schema_clik_requests,
    "clik_facilities": schema_clik_facilities,
    "afpi_p2": schema_afpi_p2,
    "cic_ph": schema_cic_ph,
    "lender_master": schema_lender_master
}

def create_tables(
    client: bigquery.Client,
    project_id: str,
    dataset_id: str,
    table_mapping: dict
) -> dict:

    tables = {}

    for table_name, schema in table_mapping.items():

        table_ref = f"{project_id}.{dataset_id}.{table_name}"

        table = bigquery.Table(
            table_ref,
            schema=schema
        )

        tables[table_name] = client.create_table(
            table,
            exists_ok=True
        )

        print(f"Table processed: {table_ref}")

    return tables

tables = create_tables(
    client=client,
    project_id=PROJECT_ID,
    dataset_id=DATASET_ID,
    table_mapping=table_mapping
)

if __name__ == "__main__":
    print("Tables created successfully:")
    for table_name, table in tables.items():
        print(f"- {table_name}: {table.full_table_id}")
