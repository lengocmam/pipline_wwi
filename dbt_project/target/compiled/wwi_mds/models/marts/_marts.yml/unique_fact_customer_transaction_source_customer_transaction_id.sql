
    
    

select
    source_customer_transaction_id as unique_field,
    count(*) as n_records

from "wwi_dw"."dwh_dwh"."fact_customer_transaction"
where source_customer_transaction_id is not null
group by source_customer_transaction_id
having count(*) > 1


