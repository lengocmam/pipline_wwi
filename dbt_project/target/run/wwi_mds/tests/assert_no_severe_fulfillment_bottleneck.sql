
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- dbt test giám sát vận hành: cảnh báo nếu có SKU nào tỷ lệ backorder trung bình > 50%
-- hoặc lead time lấy hàng trung bình > 100 giờ trong 30 ngày gần nhất — tương tự insight
-- "The Gu red shirt" (nghẽn cung ứng nghiêm trọng) mà báo cáo gốc phát hiện thủ công qua
-- Power BI. Ở đây dbt tự động hoá việc phát hiện này thành 1 test có thể chạy định kỳ.
select
    p.stock_item_name,
    avg(f.fill_rate)                     as avg_fill_rate,
    avg(f.picking_lead_time_hours)       as avg_lead_time_hours,
    sum(f.unpicked_quantity)             as total_unpicked_quantity
from "wwi_dw"."dwh_dwh"."fact_order_fulfillment_line" f
join "wwi_dw"."dwh_dwh"."dim_product" p on f.product_key = p.product_key
join "wwi_dw"."dwh_dwh"."dim_date" d    on f.date_key = d.date_key
where d.full_date >= current_date - interval '90 days'
group by p.stock_item_name
having avg(f.fill_rate) < 0.5 or avg(f.picking_lead_time_hours) > 100
  
  
      
    ) dbt_internal_test