
    
    

select
    source_invoice_line_id as unique_field,
    count(*) as n_records

from "wwi_dw"."dwh_dwh"."fact_sales_invoice_line"
where source_invoice_line_id is not null
group by source_invoice_line_id
having count(*) > 1


