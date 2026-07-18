
  
    

  create  table "wwi_dw"."dwh_mart"."dm_sales__dbt_tmp"
  
  
    as
  
  (
    select
    d.full_date                                    as invoice_date,
    d.year_number,
    d.month_number,
    d.quarter_number,
    c.customer_name,
    c.customer_category_name                        as customer_category,
    p.stock_item_name                                as product_name,
    p.brand,
    p.color_name,
    sp.full_name                                     as salesperson_name,
    f.quantity_sold,
    f.revenue_ex_tax,
    f.revenue_inc_tax,
    f.gross_profit,
    f.estimated_cogs,
    f.gross_margin_pct,
    f.average_selling_price_ex_tax,
    f.profit_per_unit
from "wwi_dw"."dwh_dwh"."fact_sales_invoice_line" f
join "wwi_dw"."dwh_dwh"."dim_date" d          on f.date_key = d.date_key
join "wwi_dw"."dwh_dwh"."dim_customer" c      on f.customer_key = c.customer_key
join "wwi_dw"."dwh_dwh"."dim_product" p       on f.product_key = p.product_key
left join "wwi_dw"."dwh_dwh"."dim_salesperson" sp on f.salesperson_key = sp.salesperson_key
  );
  