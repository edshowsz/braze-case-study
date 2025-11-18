{{
    config(
        materialized='table',
        tags=['channel-sms', 'period-quarterly']
    )
}}


with

sms_performance as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    sum(sents) as sms_sents,
    sum(deliveries) as sms_deliveries,
    sum(clicks) as sms_clicks,
    count(distinct user_id) as sms_unique_recipients,
    count(distinct case when unsubscribes > 0 then user_id end) as sms_unique_unsubscribes
from
    {{ ref('daily_sms_metrics_by_user') }}
where
    canvas_id is not null
group by
    app_group_id,
    year,
    quarter,
    canvas_id
),

sms_performance_rates as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    sms_sents,
    sms_deliveries,
    sms_clicks,
    sms_unique_recipients,
    sms_unique_unsubscribes,
    sms_deliveries / nullif(sms_sents, 0) as sms_delivery_rate,
    sms_clicks / nullif(sms_sents, 0) as sms_click_through_rate,
    sms_unique_unsubscribes / nullif(sms_unique_recipients, 0) as sms_unsubscribe_rate
from
    sms_performance
)

select * from sms_performance_rates