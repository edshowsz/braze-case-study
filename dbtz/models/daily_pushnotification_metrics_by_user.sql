  
{{ 
    config(
        materialized='table',
        tags=['channel-pushnotification', 'period-daily']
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
from {{ source('raw', 'users_messages_pushnotification_send') }}
group by all
),

opens_by_user as (
select
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    cast(to_timestamp(time) as date) as date,
    campaign_id,
    canvas_id,
    user_id,
    count(*) as opens,
from {{ source('raw', 'users_messages_pushnotification_open') }}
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
    sum(coalesce(opens.opens, 0)) as opens
from
    sents_by_user as sents
left join opens_by_user as opens using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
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