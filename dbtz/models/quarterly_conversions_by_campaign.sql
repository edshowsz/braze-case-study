{{

    config(
        materialized='table',
        tags=['conversions', 'period-quarterly']
    )
}}


with

conversions as (
select 
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    campaign_id,
    count(distinct user_id) as campaign_unique_conversions,
    count(*) as campaign_total_conversions
from
    {{ source('raw', 'users_campaigns_conversion') }}
group by
    app_group_id,
    year,
    quarter,
    campaign_id
),

converstion_rates as (
select 
    app_group_id,
    year,
    quarter,
    campaign_id,
    campaign_unique_conversions,
    campaign_total_conversions,
    campaign_total_conversions / nullif(campaign_unique_conversions, 0) as campaign_conversion_frequency
from
    conversions 
)

select * from converstion_rates