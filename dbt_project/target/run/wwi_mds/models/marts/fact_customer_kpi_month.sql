
  
    

  create  table "wwi_dw"."dwh_dwh"."fact_customer_kpi_month__dbt_tmp"
  
  
    as
  
  (
    -- Aggregate Fact: fact_customer_kpi_month | Grain: 1 khách hàng x 1 tháng
with sales_month as (
    select
        f.customer_key,
        date_trunc('month', d.full_date)::date as period_start_date,
        sum(f.revenue_ex_tax)   as revenue_ex_tax,
        sum(f.revenue_inc_tax)  as revenue_inc_tax,
        sum(f.gross_profit)     as gross_profit,
        sum(f.estimated_cogs)   as estimated_cogs,
        sum(f.quantity_sold)    as quantity_sold,
        count(distinct f.source_invoice_line_id) as invoice_count
    from "wwi_dw"."dwh_dwh"."fact_sales_invoice_line" f
    join "wwi_dw"."dwh_dwh"."dim_date" d on f.date_key = d.date_key
    group by 1, 2
),
receivables_month as (
    select
        t.customer_key,
        date_trunc('month', d.full_date)::date as period_start_date,
        sum(t.receivable_inc_tax) as receivable_inc_tax,
        sum(t.outstanding_amount) as outstanding_amount,
        sum(t.paid_amount)        as paid_amount,
        sum(t.current_ar_amount)  as current_ar_amount,
        sum(t.past_due_amount)    as past_due_amount,
        avg(t.days_to_collect)    as average_days_to_collect,
        avg(t.collection_age_days) as average_collection_age_days,
        avg(t.days_past_due)       as average_days_past_due,
        avg(case when t.is_overdue then 1.0 else 0 end) as overdue_transaction_rate
    from "wwi_dw"."dwh_dwh"."fact_customer_transaction" t
    join "wwi_dw"."dwh_dwh"."dim_date" d on t.date_key = d.date_key
    group by 1, 2
)
select
    s.customer_key,
    to_char(s.period_start_date, 'YYYYMM')::int  as period_date_key,
    s.period_start_date,
    s.revenue_ex_tax,
    s.revenue_inc_tax,
    s.gross_profit,
    s.estimated_cogs,
    s.quantity_sold,
    s.invoice_count,
    round(100.0 * s.gross_profit / nullif(s.revenue_ex_tax, 0), 6)   as gross_margin_pct,
    round(s.revenue_ex_tax / nullif(s.quantity_sold, 0), 6)          as average_selling_price_ex_tax,
    round(s.gross_profit / nullif(s.quantity_sold, 0), 6)            as profit_per_unit,
    round(s.revenue_inc_tax / nullif(s.invoice_count, 0), 6)         as average_order_value,
    round(100.0 * (s.revenue_ex_tax - lag(s.revenue_ex_tax) over (partition by s.customer_key order by s.period_start_date))
          / nullif(lag(s.revenue_ex_tax) over (partition by s.customer_key order by s.period_start_date), 0), 6) as sales_growth_rate,
    r.receivable_inc_tax,
    r.outstanding_amount,
    r.paid_amount,
    r.current_ar_amount,
    r.past_due_amount,
    round(r.outstanding_amount / nullif(r.receivable_inc_tax, 0), 6)  as receivable_outstanding_ratio,
    round(r.current_ar_amount / nullif(r.receivable_inc_tax, 0), 6)   as current_ar_ratio,
    r.average_days_to_collect,
    r.average_collection_age_days,
    r.average_days_past_due,
    r.overdue_transaction_rate
from sales_month s
left join receivables_month r
    on s.customer_key = r.customer_key
   and s.period_start_date = r.period_start_date
  );
  