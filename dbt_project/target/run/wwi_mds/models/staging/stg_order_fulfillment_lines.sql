
  create view "wwi_dw"."dwh_staging"."stg_order_fulfillment_lines__dbt_tmp"
    
    
  as (
    select
    source_order_line_id,
    order_date,
    source_customer_id,
    source_stock_item_id,
    picker_person_id,
    ordered_quantity,
    picked_quantity,
    unpicked_quantity,
    round(picked_quantity / nullif(ordered_quantity, 0), 6)   as fill_rate,
    picking_lead_time_hours,
    expected_delivery_lead_days,
    (unpicked_quantity > 0)          as is_undersupply_backordered,
    (unpicked_quantity = 0)          as is_fully_picked
from "wwi_dw"."raw_wwi"."src_order_fulfillment_lines"
where ordered_quantity is not null
  and ordered_quantity > 0
  );