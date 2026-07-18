
  create view "wwi_dw"."dwh_staging"."stg_products__dbt_tmp"
    
    
  as (
    select
    source_stock_item_id,
    trim(stock_item_name)  as stock_item_name,
    supplier_name,
    color_name,
    brand,
    size,
    lead_time_days,
    coalesce(is_chiller_stock, false) as is_chiller_stock,
    tax_rate,
    stock_group_name,
    current_unit_price,
    recommended_retail_price
from "wwi_dw"."raw_wwi"."src_products"
where source_stock_item_id is not null
  );