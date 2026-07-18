select
    source_person_id,
    full_name,
    preferred_name,
    is_employee,
    is_salesperson,
    email_address
from "wwi_dw"."raw_wwi"."src_salespeople"
where is_salesperson = true