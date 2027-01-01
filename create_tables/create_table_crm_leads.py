from google.cloud import bigquery

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "crm_leads"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

schema = [
    bigquery.SchemaField(
        "lead_id", "STRING", mode="REQUIRED", description="Unique identifier for the lead"
    ),
    bigquery.SchemaField(
        "created_at", "DATETIME", mode="NULLABLE" ,description="Timestamp when the lead was created"
    ),
    bigquery.SchemaField(
        "full_name", "STRING", mode="NULLABLE" , description="Full name of the lead"
    ),
    bigquery.SchemaField(
        "phone", "STRING", mode="NULLABLE"  , description="Phone number of the lead, it needs to be normalized to a standard format"
    ),
    bigquery.SchemaField(
        "email", "STRING", mode="NULLABLE", description="Email address of the lead"
    ),
    bigquery.SchemaField(
        "country", "STRING", mode="NULLABLE", description="Country of the lead, it needs to be normalized to a standard format"
    ),
    bigquery.SchemaField(
        "source_channel", "STRING", mode="NULLABLE", description="Source channel of the lead ['ORGANIC' 'GOOGLE_ADS' 'TIKTOK' 'FB_ADS' 'REFERRAL' 'WA_IMPORT']"
    ),

    bigquery.SchemaField(
        "employer_name", "STRING", mode="NULLABLE", description="Company name where the applicant is employed"
    ),

    bigquery.SchemaField(
        "stated_income", "STRING", mode="NULLABLE", description="Stated income of the lead it needs to be normalized to a standard format"
    ),
    bigquery.SchemaField(
        "lead_status", "STRING", mode="NULLABLE", description="Status of the lead ['NO_RESPONSE', 'QUALIFIED', 'NEW', 'CONTACTED', 'NOT_ELIGIBLE', 'MN_ONLY']"
    ),

]

table = bigquery.Table(
    table_ref,
    schema=schema
)

createtbl = client.create_table(
    table,
    exists_ok=True
)

print(f"Table ready: {createtbl.full_table_id}")