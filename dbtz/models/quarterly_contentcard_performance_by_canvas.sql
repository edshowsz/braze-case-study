{{
    config(
        materialized='table',
        tags=['channel-contentcard', 'period-quarterly']
    )
}}


with


contentcard_performance as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    sum(sents) as contentcard_sents,
    sum(clicks) as contentcard_clicks,
    count(distinct user_id) as contentcard_unique_recipients
from
    {{ ref('daily_contentcard_metrics_by_user') }}
where
    canvas_id is not null
group by
    app_group_id,
    year,
    quarter,
    canvas_id
),

contentcard_performance_rates as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    contentcard_sents,
    contentcard_clicks,
    contentcard_unique_recipients,
    contentcard_clicks / nullif(contentcard_sents, 0) as contentcard_click_through_rate
from
    contentcard_performance
)

select * from contentcard_performance_rates