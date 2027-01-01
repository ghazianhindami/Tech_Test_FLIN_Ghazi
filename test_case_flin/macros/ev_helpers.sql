{% macro ev_day(stamp, country, channel=none) %}
{% if target.type=='sqlite' %}
date({{ stamp }},case {% if channel %}when {{ channel }}='OVO' then '+0 hours'{% endif %}
 when {{ country }}='ID' then '+7 hours' when {{ country }}='PH' then '+8 hours' end)
{% else %}
date({{ stamp }},case {% if channel %}when {{ channel }}='OVO' then 'UTC'{% endif %}
 when {{ country }}='ID' then 'Asia/Jakarta' when {{ country }}='PH' then 'Asia/Manila' end)
{% endif %}
{% endmacro %}
{% macro ev_days(a,b) %}
{% if target.type=='sqlite' %}cast(julianday({{ a }})-julianday({{ b }}) as integer)
{% else %}date_diff({{ a }},{{ b }},day){% endif %}
{% endmacro %}
{% macro ev_text(expr,whole=false) %}
{% if target.type=='sqlite' %}cast({% if whole %}cast({{ expr }} as integer){% else %}{{ expr }}{% endif %} as text)
{% else %}cast({% if whole %}cast({{ expr }} as int64){% else %}{{ expr }}{% endif %} as string)
{% endif %}
{% endmacro %}
