"""Offline execution of evidence SELECTs. Staging adapted locally from the current project."""
from prepare import prepare,root,data,rate
import pandas as pd
from jinja2 import Environment,StrictUndefined
import json,sqlite3,math,re,hashlib
from pathlib import Path
tables=prepare()
out=root/'evidence_local'/'output'
out.mkdir(exist_ok=True)
con=sqlite3.connect(':memory:')
con.create_function('power',2,math.pow)
def save(name,d):
    d.to_sql(name,con,index=False,if_exists='replace')
def csv(name):
    return pd.read_csv(data/(name+'.csv'))
def sql(s):
    return pd.read_sql_query(s,con)
def export(name,d):
    d.to_csv(out/(name+'.csv'),index=False,lineterminator='\n')
for name, rows in tables.items():
    save(name,pd.DataFrame(rows))
c=csv('crm_leads')
c.country=c.country.str.strip().str.upper().map(dict(ID='ID',INA='ID',IDN='ID',INDONESIA='ID',PH='PH',PHL='PH',PHILIPPINES='PH'))
def utc(r):
    x=r.created_at
    if '/' in x:
        t=pd.to_datetime(x,format='%d/%m/%Y %H:%M').tz_localize('Asia/Jakarta' if r.country=='ID' else 'Asia/Manila')
    else: t=pd.Timestamp(x)
    return t.tz_convert('UTC').isoformat()
def phone(r):
    p=re.sub('[^0-9+]','',r.phone)
    code,digit=('62','8') if r.country=='ID' else ('63','9')
    if p.startswith('0'+digit): return '+'+code+p[1:]
    if p.startswith(digit): return '+'+code+p
    if p.startswith(code+digit): return '+'+p
    if p.startswith('+'+code+digit): return p
    return None
c.created_at=c.apply(utc,axis=1)
c.phone=c.apply(phone,axis=1)
c.full_name=c.full_name.str.strip().str.lower().str.replace(r'^(bpk|bapak|ibu|bu|pak|mr.|mrs.|ms.)\.?\s+','',regex=True).str.replace(r'\s+',' ',regex=True).str.strip()
e=c.email.fillna('').str.strip().str.lower()
qa=e.str.match(r'^qa\.(flin|ph)\+\d+@flin\.co\.id$')|e.isin(['a@a.com','asdf@gmail.com','test@test.com'])|c.full_name.str.contains(r'\b(?:test|testing|dummy|qa|asdf|qwerty)\b')
save('stg_crm_leads',c)
v=c[~qa].copy()
save('int_crm_leads_exc_test',v)
v['customer_id']=(v.country+'|'+v.phone+'|'+v.full_name).map(lambda s:hashlib.sha256(s.encode()).hexdigest().upper() if isinstance(s,str) else None)
save('int_crm_leads_distinct_people',v)
save('stg_application',csv('applications'))
loans=csv('loans').rename(columns={'tenor_months':'tenor_month'})
assert pd.to_datetime(loans.first_due_date).dt.day.max()<=28
save('stg_loans',loans)
save('numbers',pd.DataFrame({'i':range(1,loans.tenor_month.max()+1)}))
save('stg_payments',csv('payments'))
master=csv('bureau/lender_master')
master.known_aliases=master.known_aliases.map(lambda x:json.dumps(x.split('|')))
save('lender_master',master)
save('afpi_p2',csv('bureau/afpi_p2p'))
pulls=[json.loads(l) for l in (data/'bureau/clik_responses.jsonl').read_text(encoding='utf8').splitlines()]
save('clik_requests',pd.DataFrame([{k:r[k] for k in ['request_id','app_id','nik_hash']} for r in pulls]))
save('clik_facilities',pd.DataFrame([dict(**f,request_id=r['request_id'],facility_index=i) for r in pulls for i,f in enumerate(r['facilities'])]))
env=Environment(undefined=StrictUndefined)
mac=(root/'macros/ev_helpers.sql').read_text(encoding='utf-8-sig')
models='stg_clik_requests stg_clik_facilities stg_afpi_p2p stg_lender_master stg_ocr_documents stg_debt_loans stg_debt_policy int_crm_leads_flagged int_application_override int_loans_adjusted int_payment_status fct_instalments fct_loan_snapshot int_bureau_tradelines int_ocr_reconciliation int_debt_options mart_metric_counts mart_portfolio_metrics mart_metrics mart_answers'.split()
def render(f,dialect):
    expression=mac+'\n'+f.read_text(encoding='utf-8-sig')
    return env.from_string(expression).render(target={'type':dialect},ref=lambda x:x,source=lambda x,y:y,config=lambda **kw:'').strip()
def layer(name):
    if name.startswith('stg_'): return 'staging'
    if name.startswith('int_'): return 'intermediate'
    return 'mart'

# Keep file names used by previous exports and reports.
export_names={'int_crm_leads_flagged': 'ev_crm', 'int_application_override': 'ev_application', 'int_loans_adjusted': 'ev_loan', 'int_payment_status': 'ev_payment', 'fct_instalments': 'ev_instalment', 'fct_loan_snapshot': 'ev_snapshot', 'int_bureau_tradelines': 'ev_bureau', 'int_ocr_reconciliation': 'ev_ocr', 'int_debt_options': 'ev_options', 'mart_metric_counts': 'ev_counts', 'mart_portfolio_metrics': 'ev_portfolio', 'mart_metrics': 'ev_metrics', 'mart_answers': 'evidence_answers'}
for m in models:
    path=root/'models'/layer(m)/(m+'.sql')
    render(path,'bigquery')
    con.execute('create table '+m+' as '+render(path,'sqlite'))
    if m in export_names and m!='mart_answers':
        export(export_names[m],sql('select * from '+m))
answers=sql('select * from mart_answers')
assert len(sql(render(root/'analyses/evidence_answer/ev_all_answers.sql','sqlite')))==len(answers)
assert len(answers)==52 and not answers.duplicated(['metric_id','scope']).any() and answers.value.notna().all()
for f in sorted((root/'tests').glob('ev_*.sql')):
    render(f,'bigquery')
    failed=sql(render(f,'sqlite'))
    if len(failed): raise ValueError((f.name,failed.head()))
proofs=sorted((root/'analyses/evidence_answer').glob('ev_M*.sql'))
assert len(proofs)==30
for f in proofs:
    render(f,'bigquery')
    rows=sql(render(f,'sqlite'))
    metric=f.stem[3:]
    expected=answers[answers.metric_id==metric].set_index('scope').value
    assert len(rows)==len(expected),metric
    if metric=='M25':
        for r in rows.itertuples():
            result='NO LOAN' if r.verdict!='OK' else f'{int(r.principal)} / {int(r.tenor)} / {int(r.installment)}'
            assert result==expected[r.case_id],metric
    else:
        if 'country' in rows:
            assert set(rows.country)==set(expected.index),metric
            actual=rows.set_index('country').iloc[:,0]
        else:
            assert len(rows)==1
            actual=pd.Series([rows.iloc[0,0]],index=expected.index)
        for key,value in actual.items():
            assert math.isclose(float(value),float(expected[key]),abs_tol=1e-10),(metric,key)
    export(f.stem,rows)
assert 'how_computed' in answers.columns
export('answers_template', answers.rename(columns={
    'how_computed': 'how_computed (query/notebook reference)'
}))
grid=sql('select * from int_debt_options order by case_id,tenor')
grid['effective_monthly']=[rate(x.payoff_total,x.installment,x.tenor) for x in grid.itertuples()]
grid['effective_annual']=(1+grid.effective_monthly)**12-1
export('ev_options',grid)
print('Verified',len(answers),'rows;',answers.metric_id.nunique(),'metric IDs')
ref=root.parents[1]/'Solusi FLIN/output/answers_template.csv'
if ref.exists():
    comparison=answers.merge(pd.read_csv(ref,dtype=str),on=['metric_id','scope'],suffixes=('_new','_ref'))
    def equal(r):
        try:return math.isclose(float(r.value_new),float(r.value_ref),abs_tol=1e-10)
        except ValueError:return r.value_new==r.value_ref
    print('Different from earlier reference:',comparison.loc[~comparison.apply(equal,axis=1),['metric_id','scope','value_new','value_ref']].to_dict('records'))

# Build an index from the results rather than copying the values by hand.
details=pd.DataFrame(tables['answer_metrics']).set_index('metric_id').detail_model.to_dict()
lines=['# Bukti untuk 52 baris answers_template.csv','',
       'Hasil lokal dari model evidence. [Panduan dan asumsi](EVIDENCE.md) · [CSV lengkap](evidence_local/output/answers_template.csv)',
       '', 'Klik ID untuk membuka SQL, angka untuk membuka hasil per metrik, dan nama model untuk melihat baris yang mendasari hasil.',
       '', '| ID dan SQL | Cakupan | Hasil lokal | Model | Catatan |','|---|---|---:|---|---|']
for row in answers.itertuples():
    k=row.metric_id
    m=details[k]
    value=f'{float(row.value):.4%}' if k in ['M15','M18'] else row.value
    lines.append(f'| [{k}](analyses/evidence_answer/ev_{k}.sql) | {row.scope} | [{value}](evidence_local/output/ev_{k}.csv) | [{m}](models/{layer(m)}/{m}.sql) | {row.notes or ""} |')
(root/'BUKTI_METRIK.md').write_text('\n'.join(lines)+'\n',encoding='utf8')

