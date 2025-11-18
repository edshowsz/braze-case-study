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
    canvas_id,
    count(distinct user_id) as canvas_unique_conversions,
    count(*) as canvas_total_conversions
from
    {{ source('raw', 'users_canvas_conversion') }}
group by
    app_group_id,
    year,
    quarter,
    canvas_id
),

converstion_rates as (
select 
    app_group_id,
    year,
    quarter,
    canvas_id,
    canvas_unique_conversions,
    canvas_total_conversions,
    canvas_total_conversions / nullif(canvas_unique_conversions, 0) as canvas_conversion_frequency
from
    conversions 
)

select * from converstion_rates