{{
    config(
        materialized='table',
        tags=['channel-email', 'period-quarterly']
    )

}}


with

emails_performance as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    sum(sents) as email_sents,
    sum(deliveries) as email_deliveries,
    sum(opens) as email_opens,
    sum(clicks) as email_clicks,
    count(distinct user_id) as email_unique_recipients,
    count(distinct case when unsubscribes > 0 then user_id end) as email_unique_unsubscribes
from
    {{ ref('daily_email_metrics_by_user') }}
where
    canvas_id is not null
group by
    app_group_id,
    year,
    quarter,
    canvas_id
),

emails_performance_rates as (
select
    app_group_id,
    year,
    quarter,
    canvas_id,
    email_sents,
    email_deliveries,
    email_opens,
    email_clicks,
    email_unique_recipients,
    email_unique_unsubscribes,
    email_deliveries / nullif(email_sents, 0) as email_delivery_rate,
    email_opens / nullif(email_sents, 0) as email_open_rate,
    email_clicks / nullif(email_sents, 0) as email_click_through_rate,
    email_unique_unsubscribes / nullif(email_unique_recipients, 0) as email_unsubscribe_rate
from
    emails_performance   
)


select * from emails_performance_rates