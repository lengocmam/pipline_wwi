#!/bin/bash
# Load toàn bộ 6 file CSV mẫu vào raw_wwi (chạy sau khi docker compose up -d và container postgres đã sẵn sàng)
set -e

docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "\copy raw_wwi.src_customers FROM '/data/src_customers.csv' CSV HEADER"
docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "\copy raw_wwi.src_products FROM '/data/src_products.csv' CSV HEADER"
docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "\copy raw_wwi.src_salespeople FROM '/data/src_salespeople.csv' CSV HEADER"
docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "\copy raw_wwi.src_sales_invoice_lines FROM '/data/src_sales_invoice_lines.csv' CSV HEADER"
docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "\copy raw_wwi.src_order_fulfillment_lines FROM '/data/src_order_fulfillment_lines.csv' CSV HEADER"

# Cột days_to_collect trong CSV có giá trị dạng float (vd 86.0) do pandas xuất ra khi cột có NULL,
# nên phải sửa kiểu cột trước khi nạp (đã xử lý sẵn trong sql/init_staging.sql, nhưng để chắc chắn
# khi chạy trên máy khác, lệnh ALTER dưới đây là idempotent, chạy lại vô hại):
docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "ALTER TABLE raw_wwi.src_customer_transactions ALTER COLUMN days_to_collect TYPE numeric(10,1) USING days_to_collect::numeric;"
docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "\copy raw_wwi.src_customer_transactions FROM '/data/src_customer_transactions.csv' CSV HEADER"

echo "Đã nạp xong 6 bảng staging. Kiểm tra số dòng:"
docker exec -i wwi_dw_postgres psql -U postgres -d wwi_dw -c "
select 'src_customers' t, count(*) from raw_wwi.src_customers
union all select 'src_products', count(*) from raw_wwi.src_products
union all select 'src_salespeople', count(*) from raw_wwi.src_salespeople
union all select 'src_sales_invoice_lines', count(*) from raw_wwi.src_sales_invoice_lines
union all select 'src_order_fulfillment_lines', count(*) from raw_wwi.src_order_fulfillment_lines
union all select 'src_customer_transactions', count(*) from raw_wwi.src_customer_transactions;
"
