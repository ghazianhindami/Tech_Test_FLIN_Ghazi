-- A non-empty result means at least one evidence assumption should be reviewed.
select 'unresolved lead' as issue,count(*) as failures from {{ ref('int_crm_leads_flagged') }}
where is_qa=0 and (customer_id is null or phone is null) having count(*)>0
union all
select 'source key duplicated',count(*) from (
 select lead_id from {{ ref('int_crm_leads_flagged') }} group by lead_id having count(*)>1
) x having count(*)>0
union all
select 'payment conflict',count(*) from (
 select payment_id from {{ ref('int_payment_status') }} group by payment_id
 having count(distinct loan_id)>1 or count(distinct amount)>1 or count(distinct status)>1
 or count(distinct paid_at_utc)>1 or count(distinct currency)>1
) y having count(*)>0
union all
select 'missing loan or event day',count(*) from {{ ref('int_payment_status') }}
where scope is null or local_day is null having count(*)>0
union all
select 'unpaired reversal',count(*) from {{ ref('int_payment_status') }} r
where r.status='REVERSAL' and not exists (
 select 1 from {{ ref('int_payment_status') }} s where s.payment_id=r.reversal_of and s.status='SUCCESS'
 and s.loan_id=r.loan_id and s.currency=r.currency
) having count(*)>0
union all
select 'schedule size',count(*) from (
 select l.loan_id from {{ ref('int_loans_adjusted') }} l
 left join {{ ref('fct_instalments') }} i on l.loan_id=i.loan_id and i.scenario='clean'
 group by l.loan_id,l.tenor_month having count(i.i)<>l.tenor_month
) z having count(*)>0
union all
select 'unresolved document',count(*) from {{ ref('int_ocr_reconciliation') }} where income_check='unresolved' having count(*)>0
union all
select 'bureau mismatch',count(*) from {{ ref('int_bureau_tradelines') }}
where app_id is null or lender_id is null or (overlap_flag=1 and abs(outstanding-clik_balance)>0.03*clik_balance)
having count(*)>0
