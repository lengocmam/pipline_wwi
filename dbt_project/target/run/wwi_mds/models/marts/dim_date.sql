
  
    

  create  table "wwi_dw"."dwh_dwh"."dim_date__dbt_tmp"
  
  
    as
  
  (
    with date_spine as (
    select generate_series('2024-01-01'::date, '2026-12-31'::date, interval '1 day')::date as full_date
)
select
    to_char(full_date, 'YYYYMMDD')::int  as date_key,
    full_date,
    extract(day from full_date)::smallint     as day_of_month,
    extract(month from full_date)::smallint   as month_number,
    to_char(full_date, 'Month')               as month_name,
    extract(quarter from full_date)::smallint as quarter_number,
    extract(year from full_date)::smallint    as year_number,
    extract(isodow from full_date)::smallint  as day_of_week_number,
    to_char(full_date, 'Day')                 as day_of_week_name,
    (extract(isodow from full_date) in (6,7)) as is_weekend
from date_spine
  );
  