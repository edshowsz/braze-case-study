{{
    config(
        materialized='table',
        tags=['channel-whatsapp', 'period-quarterly']
    )
}}


with 

whatsapp_performance as (
select
    app_group_id,
    year,
    quarter,
    campaign_id,
    sum(sents) as whatsapp_sents,
    sum(deliveries) as whatsapp_deliveries,
    sum(unsubscribes) as whatsapp_unsubscribes,
    count(distinct user_id) as whatsapp_unique_recipients,
    count(distinct case when unsubscribes > 0 then user_id end) as whatsapp_unique_unsubscribes
from
    {{ ref('daily_whatsapp_metrics_by_user') }}
where
    campaign_id is not null
group by
    app_group_id,
    year,
    quarter,
    campaign_id
),

whatsapp_performance_rates as (
select
    app_group_id,
    year,
    quarter,
    campaign_id,
    whatsapp_sents,
    whatsapp_deliveries,
    whatsapp_unsubscribes,
    whatsapp_unique_recipients,
    whatsapp_unique_unsubscribes,
    whatsapp_deliveries / nullif(whatsapp_sents, 0) as whatsapp_delivery_rate,
    whatsapp_unique_unsubscribes / nullif(whatsapp_unique_recipients, 0) as whatsapp_unsubscribe_rate
from
    whatsapp_performance
)

select * from whatsapp_performance_rates