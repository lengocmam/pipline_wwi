
  create view "wwi_dw"."dwh_staging"."stg_sales_invoice_lines__dbt_tmp"
    
    
  as (
    -- Loại các dòng lỗi nhập liệu (quantity_sold null) — mô phỏng bước "kiểm tra chất lượng dữ liệu"
-- mà báo cáo gốc mô tả ở mục 2.4.5, nhưng thực hiện bằng dbt thay vì kiểm tra thủ công.
select
    source_invoice_line_id,
    invoice_date,
    source_customer_id,
    source_stock_item_id,
    source_person_id,
    quantity_sold,
    unit_price_ex_tax,
    revenue_ex_tax,
    tax_amount,
    revenue_inc_tax,
    estimated_cogs,
    round(revenue_ex_tax - estimated_cogs, 2)                                        as gross_profit,
    round(100.0 * (revenue_ex_tax - estimated_cogs) / nullif(revenue_ex_tax, 0), 6)   as gross_margin_pct,
    round(revenue_ex_tax / nullif(quantity_sold, 0), 6)                               as average_selling_price_ex_tax,
    round((revenue_ex_tax - estimated_cogs) / nullif(quantity_sold, 0), 6)            as profit_per_unit
from "wwi_dw"."raw_wwi"."src_sales_invoice_lines"
where quantity_sold is not null
  and quantity_sold > 0
  );