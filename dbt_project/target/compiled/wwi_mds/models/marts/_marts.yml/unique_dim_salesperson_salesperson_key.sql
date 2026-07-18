
    
    

select
    salesperson_key as unique_field,
    count(*) as n_records

from "wwi_dw"."dwh_dwh"."dim_salesperson"
where salesperson_key is not null
group by salesperson_key
having count(*) > 1


