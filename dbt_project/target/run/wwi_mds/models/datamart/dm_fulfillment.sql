
  
    

  create  table "wwi_dw"."dwh_mart"."dm_fulfillment__dbt_tmp"
  
  
    as
  
  (
    select
    d.full_date                as order_date,
    d.year_number,
    d.month_number,
    c.customer_name,
    p.stock_item_name          as product_name,
    sp.full_name                as picker_name,
    f.ordered_quantity,
    f.picked_quantity,
    f.unpicked_quantity,
    f.fill_rate,
    f.picking_lead_time_hours,
    f.expected_delivery_lead_days,
    f.is_undersupply_backordered,
    f.is_fully_picked
from "wwi_dw"."dwh_dwh"."fact_order_fulfillment_line" f
join "wwi_dw"."dwh_dwh"."dim_date" d           on f.date_key = d.date_key
join "wwi_dw"."dwh_dwh"."dim_customer" c       on f.customer_key = c.customer_key
join "wwi_dw"."dwh_dwh"."dim_product" p        on f.product_key = p.product_key
left join "wwi_dw"."dwh_dwh"."dim_salesperson" sp on f.picker_key = sp.salesperson_key
  );
  