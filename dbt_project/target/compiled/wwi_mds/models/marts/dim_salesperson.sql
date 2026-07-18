select
    md5(source_person_id::text)  as salesperson_key,
    source_person_id,
    full_name,
    preferred_name,
    email_address
from "wwi_dw"."dwh_staging"."stg_salespeople"