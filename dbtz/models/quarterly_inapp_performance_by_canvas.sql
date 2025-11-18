{{
    config(
        materialized='table',
        tags=['channel-inapp', 'period-quarterly']
    )
}}

with

inapp_performance as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    sum(impressions) as inapp_impressions,
    sum(clicks) as inapp_clicks,
    count(distinct user_id) as inapp_unique_recipients
from
    {{ ref('daily_inapp_metrics_by_user') }}
where
    canvas_id is not null
group by
    app_group_id,
    year,
    quarter,
    canvas_id
),

inapp_performance_rates as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    inapp_impressions,
    inapp_clicks,
    inapp_unique_recipients,
    inapp_clicks / nullif(inapp_impressions, 0) as inapp_click_through_rate
from
    inapp_performance
)

select * from inapp_performance_rates