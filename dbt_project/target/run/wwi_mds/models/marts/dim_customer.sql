
  
    

  create  table "wwi_dw"."dwh_dwh"."dim_customer__dbt_tmp"
  
  
    as
  
  (
    -- Star Schema: geography (city/state/country) và customer_category/buying_group được
-- denormalize thẳng vào dim_customer thay vì tách thành dim_country/dim_state_province/
-- dim_city/dim_customer_category/dim_buying_group riêng như bản Snowflake gốc trong đồ án.
select
    md5(source_customer_id::text)   as customer_key,
    source_customer_id,
    customer_name,
    customer_category_name,
    buying_group_name,
    delivery_method_name,
    credit_limit,
    account_opened_date,
    standard_discount_percentage,
    is_on_credit_hold,
    payment_days,
    delivery_city,
    delivery_state_province,
    delivery_country
from "wwi_dw"."dwh_staging"."stg_customers"
  );
  