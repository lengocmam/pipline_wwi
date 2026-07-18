
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select salesperson_key
from "wwi_dw"."dwh_dwh"."dim_salesperson"
where salesperson_key is null



  
  
      
    ) dbt_internal_test