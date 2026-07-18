
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select source_customer_id
from "wwi_dw"."dwh_dwh"."dim_customer"
where source_customer_id is null



  
  
      
    ) dbt_internal_test