
    
    

select
    source_customer_id as unique_field,
    count(*) as n_records

from "wwi_dw"."dwh_dwh"."dim_customer"
where source_customer_id is not null
group by source_customer_id
having count(*) > 1


