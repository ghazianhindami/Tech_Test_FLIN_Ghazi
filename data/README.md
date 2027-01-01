# FLIN Data Case – Data Engineer – Candidate Data Pack

All data in this pack is synthetic. Names, lenders, employers and numbers are fictional.
This pack is confidential. Do not share it. Your answers are checked against our answer key.

As-of date for every metric: 30 November 2026, end of day, in each country's local time
(Indonesia WIB = UTC+7, Philippines PHT = UTC+8).

## Files
| File | What it is | Source system |
|---|---|---|
| data/crm_leads.csv | Lead export from the CRM (GoHighLevel), Mar 2025 – Nov 2026 | GHL export |
| data/applications.csv | Credit applications with score, decision and analyst | LOS / CDT tracker |
| data/loans.csv | Disbursed loans (Indonesia and Philippines) | LMS (Rahi for ID, Finfra for PH) |
| data/payments.csv | Repayment events, including reversals | Payment gateway webhooks |
| data/bureau/clik_responses.jsonl | Indonesian bank and multifinance bureau responses (nested JSON, one line per pull) | CLIK |
| data/bureau/afpi_p2p.csv | Indonesian P2P lending bureau records | AFPI |
| data/bureau/cic_ph.csv | Philippine bureau records | CIC |
| data/bureau/lender_master.csv | Lender reference with known name aliases | Internal |
| data/drive_backfill_sample/*.txt | OCR text of 30 Credit Decision Templates from Google Drive | Drive back-fill |
| data/debt_reco_cases.json | Three borrowers for the Debt Recommendation Engine plus the current pricing and policy grid | Credit policy |
| DATA_DICTIONARY.md | Field descriptions written by the previous team | Internal wiki |
| answers_template.csv | The answer file you must complete | – |

The data dictionary was written by the previous team and has not been maintained.
Treat it as a starting point, not as the truth. Where the data and the dictionary disagree, trust evidence and explain your reasoning.
