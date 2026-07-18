
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select source_customer_transaction_id
from "wwi_dw"."dwh_dwh"."fact_customer_transaction"
where source_customer_transaction_id is null



  
  
      
    ) dbt_internal_test