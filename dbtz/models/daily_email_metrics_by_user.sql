{{
    config(
        materialized='table',
        tags=['channel-email', 'period-daily']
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
        from {{ source('raw', 'users_messages_email_send') }}
        group by all
    ),
    

    deliveries_by_user as (
        select
            app_group_id,
            extract(year from to_timestamp(time)) as year,
            extract(quarter from to_timestamp(time)) as quarter,
            cast(to_timestamp(time) as date) as date,
            campaign_id,
            canvas_id,
            user_id,
            count(*) as deliveries,
        from {{ source('raw', 'users_messages_email_delivery') }}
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
        from {{ source('raw', 'users_messages_email_open') }}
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
            count(*) as clicks
        from {{ source('raw', 'users_messages_email_click') }}
        group by all
    ),
    
    unsubscribes_by_user as (
        select
            app_group_id,
            extract(year from to_timestamp(time)) as year,
            extract(quarter from to_timestamp(time)) as quarter,
            cast(to_timestamp(time) as date) as date,
            campaign_id,
            canvas_id,
            user_id,
            count(*) as unsubscribes
        from {{ source('raw', 'users_messages_email_unsubscribe') }}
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
            sum(coalesce(deliveries.deliveries, 0)) as deliveries,
            sum(coalesce(opens.opens, 0)) as opens,
            sum(coalesce(clicks.clicks, 0)) as clicks,
            sum(coalesce(unsubscribes.unsubscribes, 0)) as unsubscribes
        from
            sents_by_user as sents
        left join deliveries_by_user as deliveries using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
        left join opens_by_user as opens using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
        left join clicks_by_user as clicks using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
        left join unsubscribes_by_user as unsubscribes using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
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