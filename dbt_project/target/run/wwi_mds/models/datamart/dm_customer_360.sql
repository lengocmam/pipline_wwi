
  
    

  create  table "wwi_dw"."dwh_mart"."dm_customer_360__dbt_tmp"
  
  
    as
  
  (
    select
    k.period_start_date,
    extract(year from k.period_start_date)::smallint  as year_number,
    extract(month from k.period_start_date)::smallint as month_number,
    c.customer_name,
    c.customer_category_name  as customer_category,
    c.credit_limit,
    c.payment_days,
    c.is_on_credit_hold,
    k.revenue_ex_tax,
    k.gross_profit,
    k.gross_margin_pct,
    k.quantity_sold,
    k.profit_per_unit,
    k.invoice_count,
    k.average_order_value,
    k.sales_growth_rate,
    k.outstanding_amount,
    k.current_ar_ratio,
    k.average_days_to_collect,
    k.average_days_past_due,
    k.overdue_transaction_rate
from "wwi_dw"."dwh_dwh"."fact_customer_kpi_month" k
join "wwi_dw"."dwh_dwh"."dim_customer" c on k.customer_key = c.customer_key
  );
  