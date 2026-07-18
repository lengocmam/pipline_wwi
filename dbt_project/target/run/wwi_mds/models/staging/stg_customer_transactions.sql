
  create view "wwi_dw"."dwh_staging"."stg_customer_transactions__dbt_tmp"
    
    
  as (
    select
    source_customer_transaction_id,
    transaction_date,
    source_customer_id,
    payment_method_name,
    transaction_type_name,
    receivable_ex_tax,
    receivable_tax_amount,
    receivable_inc_tax,
    paid_amount,
    outstanding_amount,
    coalesce(is_finalized, false)  as is_finalized,
    round(outstanding_amount / nullif(receivable_inc_tax, 0), 6)  as outstanding_ratio,
    days_to_collect,
    (current_date - transaction_date)   as collection_age_days,
    greatest((current_date - transaction_date) - payment_terms_days, 0) as days_past_due,
    case when outstanding_amount = 0 then receivable_inc_tax else 0 end as current_ar_amount,
    case when outstanding_amount > 0 and (current_date - transaction_date) > payment_terms_days
         then outstanding_amount else 0 end as past_due_amount,
    (outstanding_amount > 0 and (current_date - transaction_date) > payment_terms_days) as is_overdue
from "wwi_dw"."raw_wwi"."src_customer_transactions"
where source_customer_transaction_id is not null
  );