
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select source_order_line_id
from "wwi_dw"."dwh_dwh"."fact_order_fulfillment_line"
where source_order_line_id is null



  
  
      
    ) dbt_internal_test