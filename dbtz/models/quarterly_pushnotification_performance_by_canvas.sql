{{
    config(
        materialized='table',
        tags=['channel-pushnotification', 'period-quarterly']
    )
}}


with

pushnotification_performance as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    sum(sents) as pushnotification_sents,
    sum(opens) as pushnotification_opens,
    count(distinct user_id) as pushnotification_unique_recipients
from
    {{ ref('daily_pushnotification_metrics_by_user') }}
where
    canvas_id is not null
group by
    app_group_id,
    year,
    quarter,
    canvas_id
),

pushnotification_performance_rates as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    pushnotification_sents,
    pushnotification_opens,
    pushnotification_unique_recipients,
    pushnotification_opens / nullif(pushnotification_sents, 0) as pushnotification_open_rate
from
    pushnotification_performance
)

select * from pushnotification_performance_rates