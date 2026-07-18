
  
    

  create  table "wwi_dw"."dwh_mart"."dm_receivables__dbt_tmp"
  
  
    as
  
  (
    select
    d.full_date                   as transaction_date,
    d.year_number,
    d.month_number,
    c.customer_name,
    f.payment_method_name,
    f.transaction_type_name,
    f.receivable_inc_tax,
    f.outstanding_amount,
    f.paid_amount,
    f.outstanding_ratio,
    f.days_to_collect,
    f.collection_age_days,
    f.days_past_due,
    f.current_ar_amount,
    f.past_due_amount,
    f.is_finalized,
    f.is_overdue
from "wwi_dw"."dwh_dwh"."fact_customer_transaction" f
join "wwi_dw"."dwh_dwh"."dim_date" d      on f.date_key = d.date_key
join "wwi_dw"."dwh_dwh"."dim_customer" c  on f.customer_key = c.customer_key
  );
  