
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    source_customer_transaction_id as unique_field,
    count(*) as n_records

from "wwi_dw"."dwh_dwh"."fact_customer_transaction"
where source_customer_transaction_id is not null
group by source_customer_transaction_id
having count(*) > 1



  
  
      
    ) dbt_internal_test