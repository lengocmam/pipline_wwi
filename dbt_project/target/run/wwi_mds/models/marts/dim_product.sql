
  
    

  create  table "wwi_dw"."dwh_dwh"."dim_product__dbt_tmp"
  
  
    as
  
  (
    -- Star Schema: supplier_name và stock_group được denormalize trực tiếp (bản gốc tách
-- dim_supplier + bridge_product_stock_group many-to-many riêng).
select
    md5(source_stock_item_id::text)  as product_key,
    source_stock_item_id,
    stock_item_name,
    supplier_name,
    color_name,
    brand,
    size,
    lead_time_days,
    is_chiller_stock,
    tax_rate,
    stock_group_name,
    current_unit_price,
    recommended_retail_price
from "wwi_dw"."dwh_staging"."stg_products"
  );
  