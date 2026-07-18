
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    source_order_line_id as unique_field,
    count(*) as n_records

from "wwi_dw"."dwh_dwh"."fact_order_fulfillment_line"
where source_order_line_id is not null
group by source_order_line_id
having count(*) > 1



  
  
      
    ) dbt_internal_test