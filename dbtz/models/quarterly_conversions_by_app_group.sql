{{

    config(
        materialized='table',
        tags=['conversions', 'period-quarterly']
    )
}}


with


canvas_quarterly_users as (
select distinct
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    user_id
from
    {{ source('raw', 'users_canvas_conversion') }}
),

campaigns_quarterly_users as (
select distinct
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    user_id
from
    {{ source('raw', 'users_campaigns_conversion') }}
),

unified_quarterly_users as (
select
    app_group_id,
    year,
    quarter,
    user_id
from (
    select * from canvas_quarterly_users
    union all
    select * from campaigns_quarterly_users
)
), 

conversions as (
select 
    app_group_id,
    year,
    quarter,
    count(distinct user_id) as app_group_unique_conversions,
    count(*) as app_group_total_conversions
from
    unified_quarterly_users
group by
    app_group_id,
    year,
    quarter
),

converstion_rates as (
select 
    app_group_id,
    year,
    quarter,
    app_group_unique_conversions,
    app_group_total_conversions,
    app_group_total_conversions / nullif(app_group_unique_conversions, 0) as app_group_conversion_frequency
from
    conversions 
)

select * from converstion_rates