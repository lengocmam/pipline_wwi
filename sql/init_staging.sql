-- Staging cho project WWI Modern Data Stack — n8n đổ dữ liệu thô từ nguồn OLTP/CSV export
-- vào đây, giữ nguyên cấu trúc gốc, KHÔNG transform. Transform xử lý toàn bộ ở tầng dbt.

CREATE SCHEMA IF NOT EXISTS raw_wwi;
CREATE SCHEMA IF NOT EXISTS dwh_wwi;
CREATE SCHEMA IF NOT EXISTS mart_wwi;

DROP TABLE IF EXISTS raw_wwi.src_customers;
CREATE TABLE raw_wwi.src_customers (
    source_customer_id            integer,
    customer_name                  varchar(200),
    customer_category_name         varchar(50),
    buying_group_name              varchar(50),
    delivery_method_name           varchar(50),
    credit_limit                   numeric(18,2),
    account_opened_date            date,
    standard_discount_percentage   numeric(18,3),
    is_on_credit_hold              boolean,
    payment_days                   integer,
    delivery_city                  varchar(100),
    delivery_state_province        varchar(100),
    delivery_country               varchar(100)
);

DROP TABLE IF EXISTS raw_wwi.src_products;
CREATE TABLE raw_wwi.src_products (
    source_stock_item_id   integer,
    stock_item_name        varchar(200),
    supplier_name           varchar(200),
    color_name              varchar(30),
    brand                   varchar(50),
    size                    varchar(20),
    lead_time_days          integer,
    is_chiller_stock        boolean,
    tax_rate                numeric(18,3),
    stock_group_name        varchar(50),
    current_unit_price      numeric(18,2),
    recommended_retail_price numeric(18,2)
);

DROP TABLE IF EXISTS raw_wwi.src_salespeople;
CREATE TABLE raw_wwi.src_salespeople (
    source_person_id  integer,
    full_name          varchar(100),
    preferred_name      varchar(50),
    is_employee         boolean,
    is_salesperson      boolean,
    email_address        varchar(256)
);

DROP TABLE IF EXISTS raw_wwi.src_sales_invoice_lines;
CREATE TABLE raw_wwi.src_sales_invoice_lines (
    source_invoice_line_id  integer,
    invoice_date              date,
    source_customer_id        integer,
    source_stock_item_id      integer,
    source_person_id          integer,
    quantity_sold              numeric(18,3),
    unit_price_ex_tax          numeric(18,2),
    revenue_ex_tax              numeric(18,2),
    tax_amount                  numeric(18,2),
    revenue_inc_tax              numeric(18,2),
    estimated_cogs                numeric(18,2)
);

DROP TABLE IF EXISTS raw_wwi.src_order_fulfillment_lines;
CREATE TABLE raw_wwi.src_order_fulfillment_lines (
    source_order_line_id      integer,
    order_date                  date,
    source_customer_id          integer,
    source_stock_item_id        integer,
    picker_person_id            integer,
    ordered_quantity              numeric(18,3),
    picked_quantity                numeric(18,3),
    unpicked_quantity              numeric(18,3),
    picking_lead_time_hours        numeric(18,6),
    expected_delivery_lead_days    integer
);

DROP TABLE IF EXISTS raw_wwi.src_customer_transactions;
CREATE TABLE raw_wwi.src_customer_transactions (
    source_customer_transaction_id  integer,
    transaction_date                  date,
    source_customer_id                integer,
    payment_method_name                varchar(50),
    transaction_type_name              varchar(50),
    receivable_ex_tax                    numeric(18,2),
    receivable_tax_amount                numeric(18,2),
    receivable_inc_tax                    numeric(18,2),
    paid_amount                            numeric(18,2),
    outstanding_amount                     numeric(18,2),
    is_finalized                           boolean,
    days_to_collect                        numeric(10,1),
    payment_terms_days                     integer
);
