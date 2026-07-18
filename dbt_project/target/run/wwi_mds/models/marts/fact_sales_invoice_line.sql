
  
    

  create  table "wwi_dw"."dwh_dwh"."fact_sales_invoice_line__dbt_tmp"
  
  
    as
  
  (
    -- Fact: fact_sales_invoice_line | Grain: 1 dòng chi tiết hóa đơn (Invoice Line)
-- Business process 1 (Sales Analysis) — giữ đúng tên bảng và measures như báo cáo gốc.
select
    f.source_invoice_line_id,
    to_char(f.invoice_date, 'YYYYMMDD')::int  as date_key,
    c.customer_key,
    p.product_key,
    sp.salesperson_key,
    f.quantity_sold,
    f.unit_price_ex_tax,
    f.revenue_ex_tax,
    f.tax_amount,
    f.revenue_inc_tax,
    f.estimated_cogs,
    f.gross_profit,
    f.gross_margin_pct,
    f.average_selling_price_ex_tax,
    f.profit_per_unit
from "wwi_dw"."dwh_staging"."stg_sales_invoice_lines" f
left join "wwi_dw"."dwh_dwh"."dim_customer" c     on f.source_customer_id = c.source_customer_id
left join "wwi_dw"."dwh_dwh"."dim_product" p      on f.source_stock_item_id = p.source_stock_item_id
left join "wwi_dw"."dwh_dwh"."dim_salesperson" sp on f.source_person_id = sp.source_person_id
  );
  