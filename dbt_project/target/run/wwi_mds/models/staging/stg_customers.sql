
  create view "wwi_dw"."dwh_staging"."stg_customers__dbt_tmp"
    
    
  as (
    select
    source_customer_id,
    trim(customer_name)                    as customer_name,
    coalesce(customer_category_name, 'Unknown') as customer_category_name,
    coalesce(buying_group_name, 'None')     as buying_group_name,
    delivery_method_name,
    credit_limit,
    account_opened_date,
    coalesce(standard_discount_percentage, 0) as standard_discount_percentage,
    coalesce(is_on_credit_hold, false)      as is_on_credit_hold,
    payment_days,
    delivery_city,
    delivery_state_province,
    delivery_country
from "wwi_dw"."raw_wwi"."src_customers"
where source_customer_id is not null
  );