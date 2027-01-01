from google.cloud import bigquery

PROJECT_ID = "flin-test-case-ghazi"
DATASET_ID = "dev"
TABLE_ID = "applications"
LOCATION = "asia-southeast2"

client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

table_ref = f"{PROJECT_ID}.{DATASET_ID}.{TABLE_ID}"

schema = [
    bigquery.SchemaField(
        "app_id", "STRING", mode="REQUIRED", description="Application ID ",
    ),
    bigquery.SchemaField(
        "lead_id", "STRING", mode="NULLABLE", description="Lead ID who applied for the loan"
    ),

    bigquery.SchemaField(
        "country", "STRING", max_length=2, mode="NULLABLE",description="Country code"
    ),

    bigquery.SchemaField(
        "national_id_hash", "STRING", mode="NULLABLE", description="National ID belong to the applicant"
    ),
    
    bigquery.SchemaField(
        "applied_at", "DATETIME", mode="NULLABLE", description="Date when the application was submitted"
    ),

    bigquery.SchemaField(
        "analyst_id", "STRING", mode="NULLABLE", description="Analyst ID hash who did the decision"
    ),  

    bigquery.SchemaField(
        "score_version", "STRING", mode="NULLABLE", description="Version of the score"
    ),
    
    bigquery.SchemaField(
        "hybrid_score", "FLOAT", mode="NULLABLE", description="Hybrid score value"
    ),

    bigquery.SchemaField(
        "evidence_grade", "STRING", mode="NULLABLE", description="Evidence grade value contain [E1, E2, E3, E4]"
    ),

    bigquery.SchemaField(
        "system_recommendation", "STRING", mode="NULLABLE" ,description="System recommendation value ['APPROVE' 'REFER_MN' 'REFER' 'DECLINE' 'MANUAL']"
    ),

    bigquery.SchemaField(
        "final_decision", "STRING", mode="NULLABLE", description="Final decision value ['APPROVE' 'REFER_MN' 'REFER' 'DECLINE' 'MANUAL']"
    ),
      bigquery.SchemaField(
        "override_flag", "STRING", mode="NULLABLE", description="Flag indicating if the decision was overridden contain ['Y', 'N']"
    ),
      bigquery.SchemaField(
        "requested_amount", "INT64", mode="NULLABLE", description="Requested amount for the loan"
    ),
      bigquery.SchemaField(
        "net_income", "INT64", mode="NULLABLE", description="Net income of the applicant"
    ),
      bigquery.SchemaField(
        "existing_obligations", "INT64", mode="NULLABLE", description="Existing obligations of the applicant"
    ),

    bigquery.SchemaField(
        "decision_at", "DATETIME", mode="NULLABLE", description="Date when the decision was made"
    ),
 
      bigquery.SchemaField(
        "last_status_updated_at", "DATETIME", mode="NULLABLE", description="Date when the status was last updated"    
    ),
      bigquery.SchemaField(
        "collections_flag", "STRING", mode="NULLABLE", description="Flags indicating collection status"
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