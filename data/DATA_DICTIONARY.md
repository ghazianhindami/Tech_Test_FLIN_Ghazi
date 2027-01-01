# Data Dictionary (maintained by previous data team – last updated March 2026)

## crm_leads.csv
- lead_id: unique lead identifier.
- created_at: lead creation timestamp, ISO-8601 with time-zone offset.
- full_name, phone, email: as entered by the lead.
- country: country of the lead (ID or PH).
- source_channel: acquisition channel.
- stated_income: monthly income as typed by the lead (free text).
- lead_status: CRM pipeline status.

## applications.csv
- app_id: unique application id. One customer may apply more than once.
- lead_id: CRM lead that converted to this application.
- national_id_hash: hashed NIK (ID) or TIN (PH). Use this to identify the same person across applications.
- applied_at, decision_at: local time (WIB for ID, PHT for PH).
- analyst_id: credit analyst who made the final decision.
- score_version, hybrid_score: FLIN Hybrid Scorecard (0–100), computed at application time. PH applications are scored from 1 July 2026.
- evidence_grade: E1 (strong) to E4 (weak) quality of income and obligation evidence.
- system_recommendation: APPROVE (score 60+), REFER (50–59, analyst decides), REFER_MN (40–49, route to Mediation & Negotiation), DECLINE (<40), MANUAL (not scored).
- final_decision: APPROVE, DECLINE or REFER_MN.
- override_flag: Y when the final decision deviates from policy (set by the analyst).
- requested_amount, net_income, existing_obligations: local currency.
- last_status_updated_at: date the application or loan record was last updated.
- collections_flag: Y if the loan was ever sent to collections.

## loans.csv
- principal, installment: in major currency units (IDR or PHP).
- monthly_rate: contractual monthly rate.
- first_due_date: due date of instalment 1; instalments fall due monthly on the same day.
- settlement_mode: DIRECT_TO_CREDITORS – proceeds are paid to the customer's existing lenders, never to the customer.

## payments.csv
- payment_id: unique payment identifier.
- paid_at_utc: payment timestamp in UTC (ISO-8601), all channels.
- status: SUCCESS or REVERSAL. A REVERSAL row cancels the payment referenced in reversal_of.
- ingested_at: time the webhook landed in our database (server time).

## bureau
- clik_responses.jsonl: one JSON object per bureau pull; facilities[] lists the subject's credit facilities. collectibility 1 (current) to 5 (loss).
- afpi_p2p.csv: one row per P2P loan reported by AFPI members.
- cic_ph.csv: one row per Philippine credit contract.
- Some P2P lenders report to both CLIK and AFPI.
