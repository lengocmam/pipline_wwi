
    
    

with child as (
    select customer_key as from_field
    from "wwi_dw"."dwh_dwh"."fact_sales_invoice_line"
    where customer_key is not null
),

parent as (
    select customer_key as to_field
    from "wwi_dw"."dwh_dwh"."dim_customer"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


