# Glossy For Her — Cosmetics Store Analytics & Business Intelligence

[![Tableau Public](https://img.shields.io/badge/Tableau%20Public-Live%20Dashboard-E97627?logo=tableau&logoColor=white)](https://public.tableau.com/app/profile/mahmoud.mohamed1313/viz/Glossy_For_her/P1_Executive)
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL%20%7C%20Star%20Schema-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-5--Page%20Report-F2C811?logo=powerbi&logoColor=black)
![Excel](https://img.shields.io/badge/Excel-Executive%20Dashboard%20%2B%20VBA-217346?logo=microsoftexcel&logoColor=white)
![Python](https://img.shields.io/badge/Python-ETL%20%26%20EDA-3776AB?logo=python&logoColor=white)
![DEPI](https://img.shields.io/badge/DEPI-Data%20Analytics%20Track%20(Team%205)-8B1E3F)

An end-to-end **Data Engineering, SQL Server Data Warehousing, and Multi-Platform Business Intelligence** solution for **Glossy For Her**, a retail cosmetics store in Egypt.  
Covering a 10-month operational window (**28 November 2025 – 14 September 2026**), this project transforms raw Point-of-Sale (POS) Excel exports into a normalized **SQL Server Star Schema**, validates financial hygiene, and delivers interactive executive dashboards across **Tableau**, **Power BI**, and **Excel**.

---

## Table of Contents

1. [Business Context & Data Overview](#1-business-context--data-overview)
2. [Verified Financial Reconciliation](#2-verified-financial-reconciliation)
3. [Data Warehouse Architecture (SQL Server Star Schema)](#3-data-warehouse-architecture-sql-server-star-schema)
4. [Interactive Dashboards Showcase](#4-interactive-dashboards-showcase)
   - [Tableau BI (4 Interactive Pages)](#tableau-bi-4-interactive-pages)
   - [Power BI (5-Page Report & Data Model)](#power-bi-5-page-report--data-model)
   - [Excel Executive Dashboard (5 Sheets + VBA)](#excel-executive-dashboard-5-sheets--vba)
5. [Key Business Findings](#5-key-business-findings)
6. [Repository Structure](#6-repository-structure)
7. [How to Run](#7-how-to-run)
8. [Team & Credits](#8-team--credits)

---

## 1. Business Context & Data Overview

- **Reporting Period:** `28 Nov 2025 – 14 Sep 2026` (**289 trading days**; `2025-11` and `2026-09` are partial months).
- **Core Problem:** Daily store revenue dropped by **74%** between December 2025 and August 2026 (`~5,150 EGP/day` → `~1,340 EGP/day`). The analytics pipeline was built to separate true retail performance from internal accounting entries and diagnose the root cause of the decline.

| Dataset | Records Count | Key Fields | Description |
| :--- | :---: | :--- | :--- |
| **Sales Invoices** | 5,505 rows | `invoice_no`, `invoice_date`, `sale_type`, `final_total`, `profit` | Transaction headers (5,481 retail sales + 24 non-retail transactions). |
| **Sales Items** | 10,891 rows | `invoice_no`, `item_code`, `qty`, `price`, `unit_cost`, `line_final` | Line items sold across invoices. |
| **Purchase Invoices** | 32 rows | `invoice_no`, `purchase_date`, `acct_no`, `final_total` | Supplier inventory replenishment orders totaling **1,118,614.71 EGP**. |
| **Purchase Items** | 1,658 rows | `invoice_no`, `item_code`, `qty`, `price`, `line_final` | Goods and quantities received into store inventory. |
| **Sales Returns** | 127 rows | `return_invoice_no`, `return_date`, `original_invoice_no`, `final_total` | Customer returns and refunds totaling **-13,779.78 EGP**. |
| **Return Items** | 157 rows | `return_invoice_no`, `item_code`, `qty`, `price`, `line_final` | Individual items returned by customers. |
| **Products Catalog** | 1,437 SKUs | `item_code`, `item_name`, `product_category`, `total_qty`, `stock_cost_valuation` | Store catalog classified across 7 departments (**1,424** in-warehouse SKUs). |
| **Accounts Master** | 37 accounts | `acct_no`, `acct_name`, `nature`, `account_classification`, `is_internal` | Suppliers (15), customers (14), staff (3), partners (2), expenses (2), other (1). |

---

## 2. Verified Financial Reconciliation

Raw POS book totals include internal movements (partner withdrawals, supplier barter settlements, staff payroll, and store expenses). The data warehouse explicitly flags `is_retail_sale` and `is_internal_account` to isolate true retail performance:

- **Gross Book Sales (All 5,505 Invoices):** **978,248.29 EGP** | Profit: **198,590.41 EGP** | Margin: **20.30%**
- **Excluded Non-Retail Transactions (24 Invoices):** **-62,482.00 EGP**
- **Retail Gross Sales (5,481 Invoices):** **915,766.29 EGP** | Profit: **195,554.19 EGP**
- **Sales Returns (127 Invoices):** **-13,779.78 EGP** | Return Rate: **1.50%**
- **Retail Net Sales:** **901,986.51 EGP (~902K EGP)**
- **Retail Net Profit:** **192,534.06 EGP (~192.5K EGP)**
- **Retail Net Margin:** **21.35%**

---

## 3. Data Warehouse Architecture (SQL Server Star Schema)

The `cosmetics_store` database is modeled as a relational **Star Schema** in Microsoft SQL Server (`sql_server/schema/`), backed by pre-commit Python ETL validation (`sql_server/etl/load_data_to_sql.py`), 13 analytical T-SQL scripts (`sql_server/queries/`), and semantic BI views (`vw_*`).

### SSMS Database Diagram

![SQL Server Star Schema Database Diagram](assets/architecture/sql_server_erd.png)

### Schema Definition (Mermaid ERD)

```mermaid
erDiagram
    DimAccount {
        int acct_no PK
        string acct_name
        string nature
        string account_classification
        string classification_rationale
        bit is_internal
        decimal balance_debit
        decimal balance_credit
        decimal discount_pct
    }

    DimProduct {
        int item_code PK
        string item_name
        string normalized_item_name
        string product_scope
        string product_category
        string source_category
        decimal total_qty
        string unit
        decimal sell_price
        decimal avg_purchase_price
        decimal stock_cost_valuation
        bit is_out_of_stock
    }

    FactSalesInvoice {
        int invoice_no PK
        date invoice_date
        time order_time
        int order_hour
        int order_year
        int order_month
        string order_day_name
        bit is_weekend
        int acct_no FK
        string sale_type
        bit is_internal_account
        bit is_retail_sale
        decimal total_qty
        decimal final_total
        decimal profit
    }

    FactSalesItem {
        int sales_item_id PK
        int invoice_no FK
        int item_code FK
        decimal qty
        decimal price
        decimal unit_cost
        decimal line_final
        decimal line_profit
    }

    FactPurchaseInvoice {
        int invoice_no PK
        date purchase_date
        int acct_no FK
        decimal total_qty
        decimal final_total
    }

    FactPurchaseItem {
        int purchase_item_id PK
        int invoice_no FK
        int item_code FK
        decimal qty
        decimal price
        decimal line_final
    }

    FactSalesReturnInvoice {
        int return_invoice_no PK
        date return_date
        int original_invoice_no
        bit is_linked_to_sales
        bit is_retail_sale
        int acct_no FK
        decimal total_qty
        decimal final_total
    }

    FactSalesReturnItem {
        int return_item_id PK
        int return_invoice_no FK
        int item_code FK
        decimal qty
        decimal price
        decimal line_final
    }

    DimAccount ||--o{ FactSalesInvoice : "acct_no"
    DimAccount ||--o{ FactPurchaseInvoice : "acct_no"
    DimAccount ||--o{ FactSalesReturnInvoice : "acct_no"
    FactSalesInvoice ||--o{ FactSalesItem : "invoice_no"
    FactPurchaseInvoice ||--o{ FactPurchaseItem : "invoice_no"
    FactSalesReturnInvoice ||--o{ FactSalesReturnItem : "return_invoice_no"
    DimProduct ||--o{ FactSalesItem : "item_code"
    DimProduct ||--o{ FactPurchaseItem : "item_code"
    DimProduct ||--o{ FactSalesReturnItem : "item_code"
```

### SQL Server Query Verification (SSMS)

**1. Store Net Sales & Reconciliation (`vw_StoreNetSalesSummary`)**
![SSMS Net Sales Summary](assets/architecture/ssms_net_sales_summary.png)

**2. Monthly Traffic & Ticket Collapse (`vw_TrafficTicketMonthly`)**
![SSMS Monthly Traffic and Ticket](assets/architecture/ssms_traffic_ticket_monthly.png)

---

## 4. Interactive Dashboards Showcase

### Tableau BI (4 Interactive Pages)

> **Live Workbook:** [View Interactive Dashboard on Tableau Public](https://public.tableau.com/app/profile/mahmoud.mohamed1313/viz/Glossy_For_her/P1_Executive)  
> **Local Packaged Workbook:** [`tableau/Glossy_For_her.twbx`](tableau/Glossy_For_her.twbx)

| Page 1: Executive Overview | Page 2: Products & Categories (ABC / Pareto) |
| :---: | :---: |
| ![Tableau Executive Overview](assets/dashboards/tableau/01_executive_overview.png) | ![Tableau Products and Categories](assets/dashboards/tableau/02_products_and_categories.png) |
| **Page 3: Inventory Health & Capital Traps** | **Page 4: Traffic & Operations** |
| ![Tableau Inventory Health](assets/dashboards/tableau/03_inventory_health.png) | ![Tableau Traffic and Operations](assets/dashboards/tableau/04_traffic_and_operations.png) |

---

### Power BI (5-Page Report & Data Model)

> **Source File:** [`powerbi/Cosmetics_Store_BI_Dashboard_V2.pbix`](powerbi/Cosmetics_Store_BI_Dashboard_V2.pbix)

| Executive Overview | Product Performance & Profitability |
| :---: | :---: |
| ![Power BI Executive Overview](assets/dashboards/powerbi/01_executive_overview.png) | ![Power BI Product Performance](assets/dashboards/powerbi/02_product_performance.png) |
| **Customers & Sales Patterns** | **Inventory & Returns** |
| ![Power BI Customers and Patterns](assets/dashboards/powerbi/03_customers_and_patterns.png) | ![Power BI Inventory and Returns](assets/dashboards/powerbi/04_inventory_and_returns.png) |

<details>
<summary><strong>View Power BI Star Schema Data Model</strong></summary>

![Power BI Star Schema Model](assets/dashboards/powerbi/05_star_schema_model.png)

</details>

---

### Excel Executive Dashboard (5 Sheets + VBA)

> **Source Files:** [`excel/Glossy_Executive_Dashboard.xlsx`](excel/Glossy_Executive_Dashboard.xlsx) · [`excel/DashboardMacro.bas`](excel/DashboardMacro.bas)

| Executive Overview | Sales Patterns |
| :---: | :---: |
| ![Excel Executive Overview](assets/dashboards/excel/01_executive_overview.png) | ![Excel Sales Patterns](assets/dashboards/excel/02_sales_patterns.png) |
| **Products Overview** | **Customers Overview** |
| ![Excel Products Overview](assets/dashboards/excel/03_products_overview.png) | ![Excel Customers Overview](assets/dashboards/excel/04_customers_overview.png) |

<details>
<summary><strong>View Excel Inventory & Returns Sheet</strong></summary>

![Excel Inventory and Returns](assets/dashboards/excel/05_inventory_and_returns.png)

</details>

---

## 5. Key Business Findings

### 1. Why Did Daily Sales Fall by 74%?
Sales per trading day dropped from **~5,148 EGP/day (Dec 2025)** to **~1,343 EGP/day (Aug 2026)**:
* **Traffic / Footfall Collapse:** Daily invoices fell by **65.2%** (`29.3` → `10.2` orders/day). Over **78%** of the revenue decline came from fewer visiting customers.
* **Stable Pricing:** Average unit selling price remained flat (`72.9 EGP` → `73.7 EGP`, `+1.1%`), confirming customers did not leave due to price hikes.
* **Assortment Depletion:** Stock replenishment slowed sharply (purchased units dropped from `11,536` in Nov 2025 to `3` in Aug 2026). In-stock catalogue availability fell from **97.9%** to **63.8%** (and **62.9%** by Sep 2026), leaving **76 of the top-100 sellers** out of stock.
* **Restock Sales Lift:** When products were restocked (`>= 20` SKUs), sales jumped by **+108%**, **+78%**, and **+129%** in the following 45 days.

### 2. Product Pareto & Margin Concentration
* **Class A (523 SKUs / 42% of sold SKUs)** generate **80%** of total retail revenue, while **13 loss-making SKUs** eroded **-466.26 EGP**.
* **47.27% of stock value (158,851 EGP)** sits in dead capital (never sold or no sales in 90 days), highlighting urgent markdown/liquidation opportunities.

### 3. Shopping Cycles
* **Late-Night Peak:** Hours between **20:00 and 04:00** generate **67.20%** of total revenue (**657,337.39 EGP**).
* **Friday Peak:** Friday is the strongest trading day (**22.41%** of weekly sales / **219,197.20 EGP**), selling **76% more per day** than Monday.

---

## 6. Repository Structure

```text
Cosmetics-Store-Analytics-Business-Intelligence/
├── assets/
│   ├── architecture/                  # SSMS Database Diagram (ERD) & SQL verification screenshots
│   └── dashboards/
│       ├── tableau/                   # 4 Tableau dashboard page screenshots
│       ├── powerbi/                   # 5 Power BI report & data model screenshots
│       └── excel/                     # 5 Excel dashboard sheet screenshots
├── data/
│   ├── raw/                           # 8 raw staging CSVs (extracted from POS Excel)
│   └── processed/                     # 8 cleaned and validated CSVs
├── cleaned/                           # Mirror of cleaned CSVs used by downstream scripts
├── tableau_csv/                       # Pre-aggregated SQL view exports powering Tableau
├── scripts/
│   ├── 01_extract_excel_to_csv.py     # Extraction & assertion checks
│   ├── finalize_cleaned_data.py       # Data cleaning, taxonomy & account segmentation
│   └── parse_utils.py                 # Parsing helpers, block unpacking & date validation
├── sql_server/
│   ├── schema/                        # Table DDL, PKs, FKs, indexes, and semantic views
│   ├── etl/                           # load_data_to_sql.py (ETL loader with pre-commit checks)
│   └── queries/                       # 13 analytical & diagnostic T-SQL scripts
├── notebooks/
│   └── cosmetics_data_analysis.ipynb  # Exploratory & diagnostic Python notebook
├── tableau/
│   └── Glossy_For_her.twbx            # Packaged Tableau workbook (4 interactive dashboards)
├── powerbi/
│   └── Cosmetics_Store_BI_Dashboard_V2.pbix
├── excel/
│   ├── Glossy_Executive_Dashboard.xlsx
│   └── DashboardMacro.bas
├── documentation/                     # Project charter, literature review, requirements & design docs
├── reports/                           # Data quality & uncertain product review CSVs
├── Glossy_For_Her_Final_Pres/         # Self-contained HTML presentation (index_v4.html + video)
├── cosmetics_store.bak                # SQL Server database backup
└── README.md
```

---

## 7. How to Run

```bash
# 1. Extract raw POS Excel workbooks to CSV
python scripts/01_extract_excel_to_csv.py

# 2. Clean data, apply taxonomy, and segment accounts
python scripts/finalize_cleaned_data.py

# 3. Load tables into SQL Server and run pre-commit validation checks
python sql_server/etl/load_data_to_sql.py

# 4. Open the exploratory analysis notebook
jupyter notebook notebooks/cosmetics_data_analysis.ipynb
```

* **SQL Server:** Restore [`cosmetics_store.bak`](cosmetics_store.bak) directly in SSMS, or run the scripts in [`sql_server/schema/`](sql_server/schema/) followed by [`sql_server/etl/load_data_to_sql.py`](sql_server/etl/load_data_to_sql.py).
* **BI Dashboards:** Open [`tableau/Glossy_For_her.twbx`](tableau/Glossy_For_her.twbx) in Tableau Desktop, [`powerbi/Cosmetics_Store_BI_Dashboard_V2.pbix`](powerbi/Cosmetics_Store_BI_Dashboard_V2.pbix) in Power BI Desktop, or [`excel/Glossy_Executive_Dashboard.xlsx`](excel/Glossy_Executive_Dashboard.xlsx) in Microsoft Excel.
* **Final Presentation:** Open [`Glossy_For_Her_Final_Pres/index_v4.html`](Glossy_For_Her_Final_Pres/index_v4.html) in Chrome or Edge.

---

## 8. Team & Credits

**Digital Egypt Pioneers Initiative (DEPI) — Data Analytics Track (Team 5)**

| Member | Role | Focus | LinkedIn |
| :--- | :--- | :--- | :--- |
| **Mahmoud Abdelrazik** | Team Leader | Python & Project Coordination | [LinkedIn](https://www.linkedin.com/in/mahmoud-abdelrazik-09825b321/) |
| **Mahmoud Mohamed** | Database & Tableau | SQL Server Star Schema, T-SQL & Tableau BI | [LinkedIn](https://www.linkedin.com/in/mahmoud-mohamed-abdelhafez/) |
| **Adham Ahmed** | Data Analyst & App Dev | SQL ETL, Data Pipeline & Analytics | [LinkedIn](https://www.linkedin.com/in/adham-ahmed-793311377/) |
| **Mahmoud Khairy** | BI & Excel Analyst | Power BI & Excel Executive Dashboard | [LinkedIn](https://www.linkedin.com/in/mahmoud-khairy-06512932a/) |
| **Yousef Tamer** | BI Developer | Power BI Modeling & Reporting | [LinkedIn](https://www.linkedin.com/in/yousef-tamer-analytics) |

**Instructors & Mentors:**  
[Ammar Mostafa Kamel](https://www.linkedin.com/in/ammar-mostafa-kamel/) (Technical Track Instructor) · [Yasmin Ali](https://www.linkedin.com/in/yasmin-ali08/) (Freelancing & Coaching) · [Omar Gaber](https://www.linkedin.com/in/omar-gaber1491/) (Soft Skills Instructor)
