
  
    

  create  table "wwi_dw"."dwh_dwh"."fact_order_fulfillment_line__dbt_tmp"
  
  
    as
  
  (
    -- Fact: fact_order_fulfillment_line | Grain: 1 dòng chi tiết đơn hàng (Order Line)
-- Business process 2 (Order Fulfillment Analysis)
select
    f.source_order_line_id,
    to_char(f.order_date, 'YYYYMMDD')::int  as date_key,
    c.customer_key,
    p.product_key,
    sp.salesperson_key    as picker_key,
    f.ordered_quantity,
    f.picked_quantity,
    f.unpicked_quantity,
    f.fill_rate,
    f.picking_lead_time_hours,
    f.expected_delivery_lead_days,
    f.is_undersupply_backordered,
    f.is_fully_picked
from "wwi_dw"."dwh_staging"."stg_order_fulfillment_lines" f
left join "wwi_dw"."dwh_dwh"."dim_customer" c     on f.source_customer_id = c.source_customer_id
left join "wwi_dw"."dwh_dwh"."dim_product" p      on f.source_stock_item_id = p.source_stock_item_id
left join "wwi_dw"."dwh_dwh"."dim_salesperson" sp on f.picker_person_id = sp.source_person_id
  );
  