
{{
    config(
        materialized='table',
        tags=['channel-sms', 'period-daily']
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
        from {{ source('raw', 'users_messages_sms_send') }}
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
        from {{ source('raw', 'users_messages_sms_delivery') }}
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
        from {{ source('raw', 'users_messages_sms_shortlinkclick') }}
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
        from
            {{ source('raw', 'users_behaviors_subscriptiongroup_statechange') }}
        where
            channel = 'sms'
            and lower(subscription_status) = 'unsubscribed'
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
            sum(coalesce(clicks.clicks, 0)) as clicks,
            sum(coalesce(unsubs.unsubscribes, 0)) as unsubscribes
        from
            sents_by_user as sents
        left join deliveries_by_user as deliveries using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
        left join clicks_by_user as clicks using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
        left join unsubscribes_by_user as unsubs using (app_group_id, year, quarter, date, campaign_id, canvas_id, user_id)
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