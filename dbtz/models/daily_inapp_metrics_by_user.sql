
{{ config(
    materialized='table',
    tags=['channel-inapp', 'period-daily']
    )
}}

with

impressions_by_user as (
select
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    cast(to_timestamp(time) as date) as date,
    campaign_id,
    canvas_id,
    user_id,
    count(*) as impressions
from {{ source('raw', 'users_messages_inappmessage_impression') }}
group by all
),

clicks_by_user as (
select
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    cast(to_timestamp(time) as date) as date,
    campaign_id,
    canvas_id,
    user_id,
    count(*) as clicks,
from {{ source('raw', 'users_messages_inappmessage_click') }}
group by all
),

results as (
select
    imps.app_group_id,
    imps.year,
    imps.quarter,
    imps.date,
    imps.campaign_id,
    imps.canvas_id,
    imps.user_id,
    sum(imps.impressions) as impressions,
    sum(coalesce(clicks.clicks, 0)) as clicks
from
    impressions_by_user as imps
left join clicks_by_user as clicks using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
group by
    imps.app_group_id,
    imps.year,
    imps.quarter,
    imps.date,
    imps.campaign_id,
    imps.canvas_id,
    imps.user_id
)

select * from results