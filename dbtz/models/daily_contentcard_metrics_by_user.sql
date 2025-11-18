{{
    config(
        materialized='table',
        tags=['channel-contentcard', 'period-daily']
    )
}}


with

sents_by_user as (
select
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    cast(to_timestamp(time) as date) as date,
    campaign_id,
    canvas_id,
    user_id,
    count(*) as sents,
from {{ source('raw', 'users_messages_contentcard_send') }}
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
from {{ source('raw', 'users_messages_contentcard_click') }}
group by all
),

results as (
select
    sents.app_group_id,
    sents.year,
    sents.quarter,
    sents.date,
    sents.campaign_id,
    sents.canvas_id,
    sents.user_id,
    sum(sents.sents) as sents,
    sum(coalesce(clicks.clicks, 0)) as clicks
from
    sents_by_user as sents
left join clicks_by_user as clicks using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
group by
    sents.app_group_id,
    sents.year,
    sents.quarter,
    sents.date,
    sents.campaign_id,
    sents.canvas_id,
    sents.user_id
)

select * from results