{{
    config(
    materialized = 'table',
    tags=['unified-performance', 'period-quarterly']
    )
}}


with

results as (

select
    

    whatsapp.app_group_id,
    whatsapp.year,
    whatsapp.quarter,
    app_groups.app_group_name,
    unique_recipients.app_group_unique_recipients,
    
    coalesce(whatsapp.whatsapp_sents, 0) as whatsapp_sents,
    coalesce(whatsapp.whatsapp_deliveries, 0) as whatsapp_deliveries,
    coalesce(whatsapp.whatsapp_unique_recipients, 0) as whatsapp_unique_recipients,
    coalesce(whatsapp.whatsapp_unique_unsubscribes, 0) as whatsapp_unique_unsubscribes,
    coalesce(whatsapp.whatsapp_delivery_rate, 0) as whatsapp_delivery_rate,
    coalesce(whatsapp.whatsapp_unsubscribe_rate, 0) as whatsapp_unsubscribe_rate,
    
    coalesce(email.email_sents, 0) as email_sents,
    coalesce(email.email_deliveries, 0) as email_deliveries,
    coalesce(email.email_opens, 0) as email_opens,
    coalesce(email.email_clicks, 0) as email_clicks,
    coalesce(email.email_unique_recipients, 0) as email_unique__recipients,
    coalesce(email.email_unique_unsubscribes, 0) as email_unique_unsubscribes,
    coalesce(email.email_delivery_rate, 0) as email_delivery_rate,
    coalesce(email.email_open_rate, 0) as email_open_rate,
    coalesce(email.email_click_through_rate, 0) as email_click_through_rate,
    coalesce(email.email_unsubscribe_rate, 0) as email_unsubscribe_rate,
    
    coalesce(sms.sms_sents, 0) as sms_sents,
    coalesce(sms.sms_deliveries, 0) as sms_deliveries,
    coalesce(sms.sms_clicks, 0) as sms_clicks,
    coalesce(sms.sms_unique_recipients, 0) as sms_unique_recipients,
    coalesce(sms.sms_unique_unsubscribes, 0) as sms_unique_unsubscribes,
    coalesce(sms.sms_delivery_rate, 0) as sms_delivery_rate,
    coalesce(sms.sms_click_through_rate, 0) as sms_click_through_rate,
    coalesce(sms.sms_unsubscribe_rate, 0) as sms_unsubscribe_rate,
    
    coalesce(inapp.inapp_impressions, 0) as inapp_impressions,
    coalesce(inapp.inapp_clicks, 0) as inapp_clicks,
    coalesce(inapp.inapp_unique_recipients, 0) as inapp_unique_recipients,
    coalesce(inapp.inapp_click_through_rate, 0) as inapp_click_through_rate,
    
    coalesce(pushnotification.pushnotification_sents, 0) as pushnotification_sents,
    coalesce(pushnotification.pushnotification_opens, 0) as pushnotification_opens,
    coalesce(pushnotification.pushnotification_unique_recipients, 0) as pushnotification_unique_recipients,
    coalesce(pushnotification.pushnotification_open_rate, 0) as pushnotification_open_rate,
    
    coalesce(contentcard.contentcard_sents, 0) as contentcard_sents,
    coalesce(contentcard.contentcard_clicks, 0) as contentcard_clicks,
    coalesce(contentcard.contentcard_unique_recipients, 0) as contentcard_unique_recipients,
    coalesce(contentcard.contentcard_click_through_rate, 0) as contentcard_click_through_rate,

    coalesce(conversions.app_group_unique_conversions, 0) as unique_conversions,
    coalesce(conversions.app_group_total_conversions, 0) as total_conversions,
    coalesce(conversions.app_group_conversion_frequency, 0) as conversion_frequency,

    coalesce(purchases.app_group_unique_purchases_recipients, 0) as app_group_unique_purchases_recipients,
    coalesce(purchases.app_group_free_purchases_recipients, 0) as app_group_free_purchases_recipients,
    coalesce(purchases.app_group_paid_purchases_recipients, 0) as app_group_paid_purchases_recipients,
    coalesce(purchases.app_group_free_purchases, 0) as app_group_free_purchases,
    coalesce(purchases.app_group_paid_purchases, 0) as app_group_paid_purchases,
    coalesce(purchases.app_group_total_purchases, 0) as app_group_total_purchases,
    coalesce(purchases.app_group_total_revenue, 0) as app_group_total_revenue,
    coalesce(purchases.app_group_avg_ticket, 0) as app_group_avg_ticket


from
    {{ source('raw', 'app_groups_view') }} as app_groups

left join {{ ref('quarterly_whatsapp_performance_by_app_group') }} as whatsapp using (app_group_id)
left join {{ ref('quarterly_unique_recipients_by_app_group') }} as unique_recipients using (app_group_id, year, quarter)
left join {{ ref('quarterly_emails_performance_by_app_group') }} as email using (app_group_id, year, quarter)
left join {{ ref('quarterly_sms_performance_by_app_group') }} as sms using (app_group_id, year, quarter)
left join {{ ref('quarterly_inapp_performance_by_app_group') }} as inapp using (app_group_id, year, quarter)
left join {{ ref('quarterly_pushnotification_performance_by_app_group') }} as pushnotification using (app_group_id, year, quarter)
left join {{ ref('quarterly_contentcard_performance_by_app_group') }} as contentcard using (app_group_id, year, quarter)
left join {{ ref('quarterly_conversions_by_app_group') }} as conversions using (app_group_id, year, quarter)
left join {{ ref('quarterly_purchases_by_app_group') }} as purchases using (app_group_id, year, quarter)


)


select * from results