# WWI Data Warehouse — Modern Data Stack Edition (n8n + PostgreSQL + dbt + Metabase)

## 1. Vấn đề nghiệp vụ giải quyết

Một doanh nghiệp phân phối B2B (mô phỏng theo Wide World Importers) đang cần trả lời 3 câu hỏi lớn mà dữ liệu rời rạc trong hệ thống OLTP không trả lời được trực tiếp:

1. **Ban Giám Đốc**: Doanh thu, lợi nhuận đang tăng hay giảm? Khách hàng nào, phân khúc nào đang đóng góp nhiều nhất?
2. **Bộ phận Tài chính/Công nợ**: Đang bị chiếm dụng vốn bao nhiêu? Khách hàng nào nợ quá hạn nhiều nhất, cần nhắc thu hồi?
3. **Bộ phận Vận hành/Kho**: Sản phẩm nào đang bị nghẽn cung ứng (giao chậm, thiếu hàng liên tục), ảnh hưởng đến trải nghiệm khách hàng?

Project này giải quyết bằng cách dựng một pipeline dữ liệu chuẩn **Modern Data Stack (ELT)**: gom dữ liệu từ nhiều nguồn về 1 kho tập trung, làm sạch/mô hình hóa thành Star Schema, rồi trực quan hóa thành 3 Dashboard phục vụ đúng 3 nhóm người dùng trên — thay vì mỗi bộ phận tự query Excel/OLTP riêng lẻ, dễ sai lệch số liệu giữa các phòng ban.

## 2. Kiến trúc

![alt text](picture/image-3.png)

```
Nguồn dữ liệu (OLTP WWI: customers, products, invoices, orders, transactions)
        │
        ▼  n8n (EL, đổ nguyên trạng, không transform)
   raw_wwi (Staging - PostgreSQL)
        │
        ▼  dbt run (staging: làm sạch → marts: Star Schema dim/fact)
   dwh_dwh (4 dimension + 5 fact)
        │
        ▼  dbt run (data mart: tổng hợp phục vụ dashboard)
   dwh_mart (5 data mart)
        │
        ▼
   Metabase → 3 Dashboard
```

## 3. Cách chạy (Windows, Docker Desktop)

```powershell
cd wwi-mds
docker compose up -d          # khởi động Postgres + n8n + Metabase
.\scripts\load_staging.ps1    # nạp 6 file CSV mẫu vào raw_wwi (đã TRUNCATE trước khi nạp, chạy lại bao nhiêu lần cũng không sợ trùng dữ liệu)

cd dbt_project
$env:DBT_PROFILES_DIR = "."
dbt run     # build 20 model: staging -> dim/fact -> data mart
dbt test    # 21 test kiểm tra chất lượng dữ liệu
```

Mở **Metabase**: `http://localhost:3000` → Admin settings → Cơ sở dữ liệu → Thêm cơ sở dữ liệu → PostgreSQL với `Host: postgres`, `Port: 5432`, `Database: wwi_dw`, `User/Password: postgres/postgres` (dùng đúng tên service `postgres`, không dùng `localhost`, vì Metabase gọi từ trong mạng nội bộ Docker).

Mở **n8n**: `http://localhost:5678` → Import `n8n/workflow_extract_load.json` để xem minh hoạ kiến trúc EL (workflow này mang tính minh hoạ thiết kế, không bắt buộc chạy thật vì không có OLTP nguồn thật trong bản demo).

## 4. Hướng dẫn sử dụng — 3 Dashboard

### Dashboard 1 — "WWI - Business Overview" (cho Ban Giám Đốc)

![alt text](picture/image.png)

| Biểu đồ | Trả lời câu hỏi gì |
|---|---|
| Doanh thu tháng gần nhất (Number) | Tháng này đang bán được bao nhiêu? |
| Xu hướng doanh thu & lợi nhuận theo tháng (Line) | Đà tăng trưởng đang đi lên hay xuống? |
| DSO theo tháng (Bar) | Khách hàng đang trả tiền chậm dần hay nhanh dần? |
| Doanh thu theo phân khúc khách hàng (Pie) | Nhóm khách hàng nào (Supermarket, Wholesaler, Corporate...) đang là trụ cột doanh thu? |
| Top 10 sản phẩm Fill Rate thấp nhất (Bar) | Sản phẩm nào đang giao hàng kém nhất, cần ưu tiên xử lý? |
| Top 10 khách hàng theo doanh thu (Table) | Khách VIP nào cần chăm sóc ưu tiên? |

### Dashboard 2 — "WWI - Công nợ & Thu hồi vốn" (cho Tài chính)

![alt text](picture/image-1.png)

| Biểu đồ | Trả lời câu hỏi gì |
|---|---|
| Tổng dư nợ hiện tại (Number) | Đang bị chiếm dụng bao nhiêu vốn? |
| Số giao dịch quá hạn (Number) | Có bao nhiêu giao dịch cần nhắc thu hồi? |
| Dư nợ theo tháng (Bar) | Công nợ đang phình to hay được kiểm soát? |
| Top 5 khách hàng nợ quá hạn (Bar) | Ưu tiên gọi đòi nợ ai trước? |
| Công nợ theo phương thức thanh toán (Pie) | Kênh thanh toán nào rủi ro cao? |
| Tỷ lệ nợ trong hạn theo phân khúc (Bar) | Phân khúc khách hàng nào kỷ luật thanh toán kém nhất? |

### Dashboard 3 — "WWI - Vận hành kho & Fulfillment" (cho Operations)

![alt text](picture/image-2.png)

| Biểu đồ | Trả lời câu hỏi gì |
|---|---|
| Fill Rate trung bình (Number) | Tỷ lệ giao đủ hàng toàn hệ thống hiện đang ở mức nào? |
| Tổng số lượng chưa lấy được (Number) | Đang tồn đọng bao nhiêu đơn chưa xử lý? |
| Fill Rate theo tháng (Line) | Chất lượng vận hành có đang xấu đi theo thời gian? |
| Tỷ lệ đơn hàng lấy đủ (Pie) | Bao nhiêu % đơn giao trọn vẹn ngay lần đầu? |
| Top 5 sản phẩm nghẽn cung ứng (Bar) | SKU nào cần làm việc lại với nhà cung cấp? |

## 5. Lưu ý quan trọng — kiểm tra lại số liệu trước khi dùng thật

Trong lúc dựng dashboard, mình phát hiện dữ liệu trong `raw_wwi` có khả năng **bị nạp trùng lặp nhiều lần** — nguyên nhân: lệnh `\copy` trong script nạp dữ liệu là **INSERT thêm**, không phải ghi đè. Nếu chạy `load_staging.ps1` (hoặc từng lệnh `docker exec ... \copy`) nhiều hơn 1 lần trong lúc troubleshooting (rất dễ xảy ra vì quá trình setup Docker/Postgres/Metabase gặp khá nhiều trục trặc mạng và password), dữ liệu sẽ nhân lên theo số lần chạy.

**Dấu hiệu nhận biết**: các con số Tổng/Count trên dashboard lớn bất thường so với quy mô dữ liệu gốc (dataset gốc chỉ có 300 khách hàng, 9000 dòng hóa đơn, 7000 dòng đơn hàng, 6000 giao dịch công nợ — nếu "Số giao dịch quá hạn" hiển thị hàng chục nghìn thì gần như chắc chắn bị trùng).

**Cách kiểm tra**:
```powershell
docker exec -it wwi_dw_postgres psql -U postgres -d wwi_dw -c "select count(*) from raw_wwi.src_customer_transactions;"
docker exec -it wwi_dw_postgres psql -U postgres -d wwi_dw -c "select count(*) from raw_wwi.src_order_fulfillment_lines;"
```
Số đúng phải là `6000` và `7000`. Nếu cao hơn nhiều → bị trùng.

**Cách khắc phục**: script `load_staging.ps1`/`load_staging.sh` trong bản cập nhật này đã thêm `TRUNCATE` trước mỗi lệnh `\copy`, nên **chạy lại 1 lần** là dữ liệu sẽ tự làm sạch:
```powershell
.\scripts\load_staging.ps1
cd dbt_project
dbt run    # build lại toàn bộ dim/fact/mart với dữ liệu đã sạch
```
Sau đó vào Metabase, các câu hỏi/dashboard sẽ **tự động cập nhật số liệu đúng** (Metabase không cache dữ liệu, luôn query trực tiếp Postgres) — không cần dựng lại dashboard.

## 6. Các sự cố đã gặp và cách xử lý (troubleshooting log)

Ghi lại để dùng khi phỏng vấn — đây là kinh nghiệm vận hành thực tế, không chỉ chạy code mẫu:

| Sự cố | Nguyên nhân | Cách xử lý |
|---|---|---|
| `dbt` không nhận diện trong PowerShell | Chưa cài Python/dbt trên máy | `pip install dbt-postgres`, set `$env:DBT_PROFILES_DIR = "."` vì dbt mặc định tìm profile ở `~/.dbt/` |
| `bash: No such file or directory` | WSL bị lỗi, không dùng được script `.sh` | Viết bản `.ps1` tương đương chạy thẳng bằng PowerShell |
| n8n báo `Unrecognized node type: executeCommand` | Node "Execute Command" bị vô hiệu hóa mặc định (rủi ro bảo mật chạy shell tùy ý) | Bỏ node đó, dùng orchestrator riêng (cron/Airflow/dbt Cloud) để trigger `dbt run` trong thực tế |
| Metabase báo "The connection attempt failed" | Volume Postgres cũ giữ password khác với biến môi trường mới trong `docker-compose.yml` (biến `POSTGRES_PASSWORD` chỉ áp dụng lúc khởi tạo lần đầu) | `docker compose down -v` để xoá volume, `up -d` lại để Postgres khởi tạo sạch |
| Metabase báo `UnknownHostException: postgres` | Container Metabase và Postgres tạm thời chưa cùng ổn định trên network lúc mới `up -d`, hoặc log cũ còn sót | `docker exec wwi_dw_metabase sh -c "getent hosts postgres"` để xác minh DNS, restart container nếu cần |
| Metabase timeout `TimeoutException... BasicResourcePool` | JVM của Metabase thiếu RAM cấp cho Docker Desktop | Tăng RAM cấp cho Docker Desktop (Settings → Resources, tối thiểu 4GB), hoặc tạm `docker compose stop n8n` để giải phóng tài nguyên |
| Số liệu Dashboard lớn bất thường (nợ quá hạn 13,968 > tổng 6,000 giao dịch) | Dữ liệu `raw_wwi` bị nạp trùng do chạy `\copy` nhiều lần khi troubleshooting | Thêm `TRUNCATE` trước mỗi `\copy` trong script nạp (đã sửa ở bản này), chạy lại `load_staging.ps1` + `dbt run` |

## 7. Chi tiết Star Schema (Dim/Fact) và Data Mart

### 7.1 Sơ đồ quan hệ (ERD)
![alt text](picture/image-4.png)
### 7.2 Dimension (4 bảng, schema `dwh_dwh`)

| Bảng | Grain | Cột chính |
|---|---|---|
| `dim_date` | 1 ngày | `date_key`, `full_date`, `month_name`, `quarter_number`, `is_weekend` |
| `dim_customer` | 1 khách hàng | `customer_key`, `customer_name`, `customer_category_name`, `buying_group_name`, `credit_limit`, `is_on_credit_hold`, `delivery_city/state/country` (denormalize 1 tầng — Star Schema) |
| `dim_product` | 1 sản phẩm | `product_key`, `stock_item_name`, `supplier_name`, `stock_group_name`, `current_unit_price` (denormalize supplier + stock group — Star Schema) |
| `dim_salesperson` | 1 nhân viên bán hàng | `salesperson_key`, `full_name`, `email_address` |

### 7.3 Fact (5 bảng, schema `dwh_dwh`)

| Bảng | Grain | Business process | Measures chính |
|---|---|---|---|
| `fact_sales_invoice_line` | 1 dòng hóa đơn | Sales Analysis | `quantity_sold`, `revenue_ex_tax`, `gross_profit`, `gross_margin_pct`, `profit_per_unit` |
| `fact_order_fulfillment_line` | 1 dòng đơn hàng | Order Fulfillment Analysis | `ordered_quantity`, `fill_rate`, `picking_lead_time_hours`, `is_undersupply_backordered` |
| `fact_customer_transaction` | 1 giao dịch công nợ | Customer Payment Analysis | `receivable_inc_tax`, `outstanding_amount`, `days_past_due`, `is_overdue` |
| `fact_business_kpi_month` | 1 tháng (toàn doanh nghiệp) | Aggregate — tổng hợp từ 2 fact trên bằng CTE + `LAG()` | `sales_growth_rate`, `receivable_outstanding_ratio`, `gross_margin_pct` |
| `fact_customer_kpi_month` | 1 khách hàng x 1 tháng | Aggregate — tổng hợp theo từng khách hàng | `sales_growth_rate`, `current_ar_ratio` (dùng `LAG() OVER (PARTITION BY customer_key ...)`) |

### 8.4 Data Mart (5 bảng, schema `dwh_mart`)

| Data Mart | Nguồn (fact + dim join) | Phục vụ Dashboard |
|---|---|---|
| `dm_sales` | `fact_sales_invoice_line` + `dim_date/customer/product/salesperson` | Business Overview |
| `dm_fulfillment` | `fact_order_fulfillment_line` + `dim_date/customer/product/salesperson` | Vận hành kho |
| `dm_receivables` | `fact_customer_transaction` + `dim_date/customer` | Công nợ & Thu hồi vốn |
| `dm_customer_360` | `fact_customer_kpi_month` + `dim_customer` | Business Overview, Công nợ |
| `dm_monthly_business_kpi` | `fact_business_kpi_month` | Business Overview |

## 8. Cấu trúc thư mục

```
wwi-mds/
├── docker-compose.yml
├── data/                      # CSV mẫu (customers, products, salespeople, invoice/order/transaction lines)
├── sql/init_staging.sql       # DDL raw_wwi / dwh_wwi / mart_wwi
├── scripts/
│   ├── gen_wwi_data.py        # script sinh dữ liệu giả lập
│   ├── load_staging.sh        # nạp CSV vào staging (bash/WSL)
│   └── load_staging.ps1       # nạp CSV vào staging (PowerShell, có TRUNCATE chống trùng)
├── n8n/workflow_extract_load.json   # workflow minh hoạ kiến trúc EL
└── dbt_project/
    ├── models/staging/        # làm sạch dữ liệu thô
    ├── models/marts/          # Star Schema: dim_*, fact_*
    ├── models/datamart/       # 5 data mart phục vụ dashboard
    └── tests/                 # data quality tests
```
