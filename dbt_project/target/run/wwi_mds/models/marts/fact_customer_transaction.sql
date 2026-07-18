
  
    

  create  table "wwi_dw"."dwh_dwh"."fact_customer_transaction__dbt_tmp"
  
  
    as
  
  (
    -- Fact: fact_customer_transaction | Grain: 1 giao dịch tài chính của khách hàng
-- Business process 3 (Customer Payment Analysis)
select
    f.source_customer_transaction_id,
    to_char(f.transaction_date, 'YYYYMMDD')::int  as date_key,
    c.customer_key,
    f.payment_method_name,
    f.transaction_type_name,
    f.receivable_ex_tax,
    f.receivable_tax_amount,
    f.receivable_inc_tax,
    f.paid_amount,
    f.outstanding_amount,
    f.outstanding_ratio,
    f.days_to_collect,
    f.collection_age_days,
    f.days_past_due,
    f.current_ar_amount,
    f.past_due_amount,
    f.is_finalized,
    f.is_overdue
from "wwi_dw"."dwh_staging"."stg_customer_transactions" f
left join "wwi_dw"."dwh_dwh"."dim_customer" c on f.source_customer_id = c.source_customer_id
  );
  