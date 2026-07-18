
  
    

  create  table "wwi_dw"."dwh_mart"."dm_monthly_business_kpi__dbt_tmp"
  
  
    as
  
  (
    select
    period_start_date,
    extract(year from period_start_date)::smallint  as year_number,
    extract(month from period_start_date)::smallint as month_number,
    revenue_ex_tax   as net_revenue,
    gross_profit,
    gross_margin_pct,
    profit_per_unit,
    quantity_sold,
    invoice_count,
    average_order_value,
    sales_growth_rate,
    receivable_inc_tax  as total_ar,
    past_due_amount,
    receivable_outstanding_ratio,
    average_days_to_collect  as dso_days,
    overdue_transaction_rate
from "wwi_dw"."dwh_dwh"."fact_business_kpi_month"
  );
  