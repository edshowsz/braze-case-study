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
    campaign_id,
    count(distinct user_id) as campaign_unique_recipients
from
    {{ ref('unified_recipients') }}
group by
    app_group_id,
    year,
    quarter,
    campaign_id