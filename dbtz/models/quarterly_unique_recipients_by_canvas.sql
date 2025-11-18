{{ 
    config(
        materialized='table',
        tags=['recipients', 'period-quarterly']
    ) 
}}


select 
    app_group_id,
    year,
    quarter,
    canvas_id,
    count(distinct user_id) as canvas_unique_recipients
from
    {{ ref('unified_recipients') }}
where
    canvas_id is not null
group by
    app_group_id,
    year,
    quarter,
    canvas_id