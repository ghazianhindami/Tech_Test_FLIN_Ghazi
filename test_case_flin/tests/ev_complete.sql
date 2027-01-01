select metric_id,scope from {{ ref('mart_answers') }}
group by metric_id,scope having count(*)<>1 or count(value)<>1
union all
select 'total','ALL' from (select count(*) as n from {{ ref('mart_answers') }}) q where n<>52
union all
select m.metric_id,m.scope from {{ ref('mart_metrics') }} m
left join {{ source('flin_python', 'answer_metrics') }} t on m.metric_id=t.metric_id and m.scope=t.scope
where t.metric_id is null
