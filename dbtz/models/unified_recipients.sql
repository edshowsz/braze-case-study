{{ config(
    materialized = 'table',
    tags=['recipients']
    )
}}

select distinct
    app_group_id,
    year,
    quarter,
    campaign_id,
    canvas_id,
    user_id
from (
    select distinct app_group_id, year, quarter, campaign_id, canvas_id, user_id from {{ ref('daily_whatsapp_metrics_by_user') }}
    union all
    select distinct app_group_id, year, quarter, campaign_id, canvas_id, user_id from {{ ref('daily_email_metrics_by_user') }}
    union all
    select distinct app_group_id, year, quarter, campaign_id, canvas_id, user_id from {{ ref('daily_sms_metrics_by_user') }}
    union all
    select distinct app_group_id, year, quarter, campaign_id, canvas_id, user_id from {{ ref('daily_inapp_metrics_by_user') }}
    union all
    select distinct app_group_id, year, quarter, campaign_id, canvas_id, user_id from {{ ref('daily_pushnotification_metrics_by_user') }}  
    union all
    select distinct app_group_id, year, quarter, campaign_id, canvas_id, user_id from {{ ref('daily_contentcard_metrics_by_user') }}
) as all_users