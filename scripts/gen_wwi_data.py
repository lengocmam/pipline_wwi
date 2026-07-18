"""
Sinh dữ liệu OLTP giả lập theo đúng cấu trúc nghiệp vụ của Wide World Importers (WWI)
đã mô tả trong báo cáo (Chương 1-2): Application/Purchasing/Sales/Warehouse.

Mục tiêu: có nguồn dữ liệu để n8n "extract" (ở đây simulate = xuất CSV, đóng vai trò
kết quả n8n Postgres/HTTP node kéo về) và nạp vào Staging, sau đó dbt transform thành
đúng các bảng Dimension/Fact/Data Mart đã liệt kê trong báo cáo — nhưng theo Star Schema
(denormalize 1 tầng) thay vì Snowflake Schema (chuẩn hóa nhiều tầng) như bản gốc.
"""
import random
from datetime import datetime, timedelta
import pandas as pd
from faker import Faker

fake = Faker()
random.seed(7)
Faker.seed(7)

N_CUSTOMERS = 300
N_PRODUCTS = 120
N_SALESPEOPLE = 20
N_INVOICE_LINES = 9000
N_ORDER_LINES = 7000
N_CUSTOMER_TXN = 6000
START = datetime(2024, 1, 1)
END = datetime(2026, 6, 30)

CUSTOMER_CATEGORIES = ["Novelty Shop", "Supermarket", "Gift Store", "Corporate", "Wholesaler"]
BUYING_GROUPS = ["Tailspin Toys", "Wingtip Toys", "Independent", "None"]
DELIVERY_METHODS = ["Delivery Van", "Post", "Courier", "Customer Collect"]
PAYMENT_METHODS = ["Cash", "Cheque", "EFT", "Credit Card"]
TRANSACTION_TYPES = ["Invoice", "Credit Note", "Payment Received", "Adjustment"]
STOCK_GROUPS = ["Clothing", "Novelty Items", "Packaging Materials", "Toys", "Mugs", "Airline Novelties"]
CITIES = [
    ("Ho Chi Minh City", "HCMC", "Vietnam"),
    ("Hanoi", "Hanoi", "Vietnam"),
    ("Da Nang", "Da Nang", "Vietnam"),
    ("Seattle", "Washington", "United States"),
    ("Sydney", "NSW", "Australia"),
]

def rand_date(start=START, end=END):
    return start + timedelta(days=random.randint(0, (end - start).days))

# ---------------- Dimension source tables ----------------
salespeople = pd.DataFrame({
    "source_person_id": range(1, N_SALESPEOPLE + 1),
    "full_name": [fake.name() for _ in range(N_SALESPEOPLE)],
    "preferred_name": None,
    "is_employee": True,
    "is_salesperson": [random.random() < 0.7 for _ in range(N_SALESPEOPLE)],
    "email_address": None,
})
salespeople["preferred_name"] = salespeople["full_name"].apply(lambda n: n.split()[0])
salespeople["email_address"] = salespeople["full_name"].apply(lambda n: n.lower().replace(" ", ".") + "@wwi-demo.com")

suppliers_pool = [fake.company() for _ in range(15)]

products = pd.DataFrame({
    "source_stock_item_id": range(1, N_PRODUCTS + 1),
    "stock_item_name": [f"{fake.word().capitalize()} {random.choice(STOCK_GROUPS)}" for _ in range(N_PRODUCTS)],
    "supplier_name": [random.choice(suppliers_pool) for _ in range(N_PRODUCTS)],
    "color_name": [random.choice(["Black", "White", "Red", "Blue", "N/A"]) for _ in range(N_PRODUCTS)],
    "brand": [fake.company_suffix() + " Brand" for _ in range(N_PRODUCTS)],
    "size": [random.choice(["XS", "S", "M", "L", "XL", "N/A"]) for _ in range(N_PRODUCTS)],
    "lead_time_days": [random.choice([1, 3, 7, 14]) for _ in range(N_PRODUCTS)],
    "is_chiller_stock": [random.random() < 0.1 for _ in range(N_PRODUCTS)],
    "tax_rate": 10.0,
    "stock_group_name": [random.choice(STOCK_GROUPS) for _ in range(N_PRODUCTS)],
})
unit_cost = [round(random.uniform(2, 80), 2) for _ in range(N_PRODUCTS)]
products["current_unit_price"] = [round(c * random.uniform(1.4, 2.2), 2) for c in unit_cost]
products["recommended_retail_price"] = (products["current_unit_price"] * 1.15).round(2)
products["_unit_cost"] = unit_cost  # giữ lại phục vụ tính COGS ở staging (không có trong DWH thật)

customers = pd.DataFrame({
    "source_customer_id": range(1, N_CUSTOMERS + 1),
    "customer_name": [fake.company() for _ in range(N_CUSTOMERS)],
    "customer_category_name": [random.choice(CUSTOMER_CATEGORIES) for _ in range(N_CUSTOMERS)],
    "buying_group_name": [random.choice(BUYING_GROUPS) for _ in range(N_CUSTOMERS)],
    "delivery_method_name": [random.choice(DELIVERY_METHODS) for _ in range(N_CUSTOMERS)],
    "credit_limit": [random.choice([1000, 2000, 5000, 10000, 20000]) for _ in range(N_CUSTOMERS)],
    "account_opened_date": [rand_date(datetime(2020, 1, 1), datetime(2024, 12, 31)) for _ in range(N_CUSTOMERS)],
    "standard_discount_percentage": [round(random.uniform(0, 10), 2) for _ in range(N_CUSTOMERS)],
    "is_on_credit_hold": [random.random() < 0.05 for _ in range(N_CUSTOMERS)],
    "payment_days": [random.choice([14, 30, 45, 60]) for _ in range(N_CUSTOMERS)],
})
_city_choice = [random.choice(CITIES) for _ in range(N_CUSTOMERS)]
customers["delivery_city"] = [c[0] for c in _city_choice]
customers["delivery_state_province"] = [c[1] for c in _city_choice]
customers["delivery_country"] = [c[2] for c in _city_choice]

# ---------------- Fact source: sales invoices ----------------
inv_rows = []
invoice_id_seq = 500000
for _ in range(N_INVOICE_LINES):
    invoice_id_seq += 1
    cust = customers.sample(1).iloc[0]
    prod = products.sample(1).iloc[0]
    sp = salespeople[salespeople["is_salesperson"]].sample(1).iloc[0]
    qty = random.choices([1, 2, 5, 10, 20], weights=[35, 30, 20, 10, 5])[0]
    inv_date = rand_date()
    unit_price = prod["current_unit_price"] * (1 - cust["standard_discount_percentage"] / 100)
    revenue_ex_tax = round(qty * unit_price, 2)
    tax_amount = round(revenue_ex_tax * prod["tax_rate"] / 100, 2)
    cogs = round(qty * prod["_unit_cost"], 2)
    inv_rows.append({
        "source_invoice_line_id": invoice_id_seq,
        "invoice_date": inv_date.date().isoformat(),
        "source_customer_id": cust["source_customer_id"],
        "source_stock_item_id": prod["source_stock_item_id"],
        "source_person_id": sp["source_person_id"],
        "quantity_sold": qty,
        "unit_price_ex_tax": round(unit_price, 2),
        "revenue_ex_tax": revenue_ex_tax,
        "tax_amount": tax_amount,
        "revenue_inc_tax": round(revenue_ex_tax + tax_amount, 2),
        "estimated_cogs": cogs,
    })
sales_invoice_lines = pd.DataFrame(inv_rows)
# mô phỏng ~0.5% dòng lỗi nhập liệu (qty null) như thực tế nguồn OLTP luôn có rác
sales_invoice_lines.loc[sales_invoice_lines.sample(frac=0.005, random_state=3).index, "quantity_sold"] = None

# ---------------- Fact source: order fulfillment ----------------
ord_rows = []
order_id_seq = 700000
for _ in range(N_ORDER_LINES):
    order_id_seq += 1
    cust = customers.sample(1).iloc[0]
    prod = products.sample(1).iloc[0]
    picker = salespeople.sample(1).iloc[0]
    order_date = rand_date()
    ordered_qty = random.choices([1, 2, 5, 10, 20, 50], weights=[30, 25, 20, 15, 7, 3])[0]
    # 3 sản phẩm cố tình bị lỗi cung ứng nặng (mô phỏng insight "The Gu red shirt" trong báo cáo gốc)
    is_bottleneck_sku = prod["source_stock_item_id"] in (5, 42, 88)
    if is_bottleneck_sku:
        unpicked = int(ordered_qty * random.uniform(0.6, 0.95))
        lead_time_hours = round(random.uniform(700, 1300), 2)
    else:
        unpicked = 0 if random.random() < 0.93 else int(ordered_qty * random.uniform(0.05, 0.3))
        lead_time_hours = round(random.uniform(8, 14), 2)
    picked = ordered_qty - unpicked
    ord_rows.append({
        "source_order_line_id": order_id_seq,
        "order_date": order_date.date().isoformat(),
        "source_customer_id": cust["source_customer_id"],
        "source_stock_item_id": prod["source_stock_item_id"],
        "picker_person_id": picker["source_person_id"],
        "ordered_quantity": ordered_qty,
        "picked_quantity": picked,
        "unpicked_quantity": unpicked,
        "picking_lead_time_hours": lead_time_hours,
        "expected_delivery_lead_days": random.choice([1, 2, 3, 5, 7]),
    })
order_fulfillment_lines = pd.DataFrame(ord_rows)

# ---------------- Fact source: customer transactions ----------------
txn_rows = []
txn_id_seq = 900000
for _ in range(N_CUSTOMER_TXN):
    txn_id_seq += 1
    cust = customers.sample(1).iloc[0]
    txn_date = rand_date()
    txn_type = random.choices(TRANSACTION_TYPES, weights=[55, 8, 32, 5])[0]
    receivable_ex_tax = round(random.uniform(50, 5000), 2)
    receivable_tax = round(receivable_ex_tax * 0.10, 2)
    receivable_inc_tax = round(receivable_ex_tax + receivable_tax, 2)
    is_paid_full = random.random() < 0.7
    paid_amount = receivable_inc_tax if is_paid_full else round(receivable_inc_tax * random.uniform(0, 0.9), 2)
    outstanding = round(receivable_inc_tax - paid_amount, 2)
    days_to_collect = random.randint(1, 90) if is_paid_full else None
    txn_rows.append({
        "source_customer_transaction_id": txn_id_seq,
        "transaction_date": txn_date.date().isoformat(),
        "source_customer_id": cust["source_customer_id"],
        "payment_method_name": random.choice(PAYMENT_METHODS),
        "transaction_type_name": txn_type,
        "receivable_ex_tax": receivable_ex_tax,
        "receivable_tax_amount": receivable_tax,
        "receivable_inc_tax": receivable_inc_tax,
        "paid_amount": paid_amount,
        "outstanding_amount": outstanding,
        "is_finalized": is_paid_full,
        "days_to_collect": days_to_collect,
        "payment_terms_days": cust["payment_days"],
    })
customer_transactions = pd.DataFrame(txn_rows)

# ---------------- Write outputs ----------------
products = products.drop(columns=["_unit_cost"])  # cột nội bộ, không xuất ra "nguồn" (giữ trong staging riêng cho COGS)
customers.to_csv("/home/claude/wwi-mds/data/src_customers.csv", index=False)
products.to_csv("/home/claude/wwi-mds/data/src_products.csv", index=False)
salespeople.to_csv("/home/claude/wwi-mds/data/src_salespeople.csv", index=False)
sales_invoice_lines.to_csv("/home/claude/wwi-mds/data/src_sales_invoice_lines.csv", index=False)
order_fulfillment_lines.to_csv("/home/claude/wwi-mds/data/src_order_fulfillment_lines.csv", index=False)
customer_transactions.to_csv("/home/claude/wwi-mds/data/src_customer_transactions.csv", index=False)

print("customers:", customers.shape)
print("products:", products.shape)
print("salespeople:", salespeople.shape)
print("sales_invoice_lines:", sales_invoice_lines.shape)
print("order_fulfillment_lines:", order_fulfillment_lines.shape)
print("customer_transactions:", customer_transactions.shape)
