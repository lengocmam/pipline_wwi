
  
    

  create  table "wwi_dw"."dwh_dwh"."dim_salesperson__dbt_tmp"
  
  
    as
  
  (
    select
    md5(source_person_id::text)  as salesperson_key,
    source_person_id,
    full_name,
    preferred_name,
    email_address
from "wwi_dw"."dwh_staging"."stg_salespeople"
  );
  