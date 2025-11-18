{{
    config(
        materialized='table',
        tags=['period-quarterly']
    )
}}


with


purchases as (
select
    app_group_id,
    extract(year from to_timestamp(time)) as year,
    extract(quarter from to_timestamp(time)) as quarter,
    count(distinct user_id) as app_group_unique_purchases_recipients,
    count(distinct case when price = 0 then user_id end) as app_group_free_purchases_recipients,
    count(distinct case when price > 0 then user_id end) as app_group_paid_purchases_recipients,
    sum(case when price = 0 then 1 else 0 end) as app_group_free_purchases,
    sum(case when price > 0 then 1 else 0 end) as app_group_paid_purchases,
    sum(price) as app_group_total_revenue,
    count(*) as app_group_total_purchases
from
    {{ source('raw', 'users_behaviors_purchase') }}
group by
    app_group_id,
    year,
    quarter
),

results as (
select
    app_group_id,
    year,
    quarter,
    app_group_unique_purchases_recipients,
    app_group_free_purchases_recipients,
    app_group_paid_purchases_recipients,
    app_group_free_purchases,
    app_group_paid_purchases,
    app_group_total_purchases,
    app_group_total_revenue,
    app_group_paid_purchases / nullif(app_group_paid_purchases_recipients, 0) as app_group_avg_ticket
from
    purchases
)

select * from results

