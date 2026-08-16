![SQL Server](https://img.shields.io/badge/Database-SQL%20Server-CC2927?style=flat-square&logo=microsoftsqlserver&logoColor=white) ![T--SQL](https://img.shields.io/badge/Language-T--SQL-4479A1?style=flat-square) ![Power BI](https://img.shields.io/badge/BI%20Tool-Power%20BI-F2C811?style=flat-square&logo=powerbi&logoColor=black) ![DAX](https://img.shields.io/badge/Language-DAX-707070?style=flat-square) ![Architecture](https://img.shields.io/badge/Architecture-Medallion-1f6feb?style=flat-square) ![Model](https://img.shields.io/badge/Model-Star%20Schema-2ea44f?style=flat-square)

# 🚚 Supply Chain Analytics Platform

### *"Supply Chain Command Center"* — order-to-delivery visibility, built on a SQL Server medallion warehouse and a 7-page Power BI report

A supply chain isn't just goods moving from A to B — every delay shows up later as a customer complaint or a margin leak. This project turns a raw, messy order-fulfillment extract into a governed **Bronze → Silver → Gold** warehouse in SQL Server, then layers a **star-schema Power BI report** on top so the business can see sales, logistics, and customer performance in one place instead of in a spreadsheet.

<br>

<table>
<tr>
<td align="center"><b>180,519</b><br/><sub>order line items</sub></td>
<td align="center"><b>65,752</b><br/><sub>orders</sub></td>
<td align="center"><b>20,652</b><br/><sub>customers</sub></td>
<td align="center"><b>118</b><br/><sub>products</sub></td>
</tr>
<tr>
<td align="center"><b>603</b><br/><sub>salespeople</sub></td>
<td align="center"><b>51 / 11</b><br/><sub>categories / departments</sub></td>
<td align="center"><b>2015 – 2018</b><br/><sub>date range covered</sub></td>
<td align="center"><b>7 pages · 32 measures</b><br/><sub>Power BI report</sub></td>
</tr>
</table>

---

## 📑 Table of Contents

1. [Overview](#-overview)
2. [Tech Stack](#-tech-stack)
3. [Architecture](#-architecture)
4. [Repository Structure](#-repository-structure)
5. [Dataset](#-dataset)
6. [Bronze Layer](#-bronze-layer--raw-landing)
7. [Data Validation](#-data-validation--profiling)
8. [Silver Layer](#-silver-layer--cleansing--conforming)
9. [Gold Layer](#-gold-layer--star-schema)
10. [Star Schema Diagram](#-star-schema-diagram)
11. [Power BI Report](#-power-bi-report)
12. [Executive Insights & Recommendations](#-executive-insights--recommendations)
13. [Known Limitations & Roadmap](#-known-limitations--roadmap)
14. [Design Decisions](#-design-decisions)
15. [How to Reproduce](#-how-to-reproduce)
16. [License](#-license)

---

## 🎯 Overview

The project answers five recurring supply-chain questions, each mapped to a dashboard page:

| # | Business Question | Answered on |
|---|---|---|
| 1 | Which markets, regions, and salespeople drive revenue — and how does it trend year over year? | `Overview` · `Salesman` |
| 2 | Which customer segments and age groups generate repeat business, and where do they live? | `Customers` |
| 3 | Which shipping modes and delivery statuses drive late-delivery risk, and when does it peak? | `Orders` |
| 4 | Which product categories balance high price against high volume, and where does profit concentrate? | `Products` |
| 5 | What commercial and operational levers would move the needle on profitability? | `Insight & Recommendation` |

Two deliberate design choices shape the whole project:

- **The warehouse does the cleaning, not the report.** Every type coercion, trim, dedup, and standardization happens once in T-SQL (Silver layer) so the semantic model only has to model relationships and write DAX — not fight dirty strings.
- **The Gold layer is a real star schema**, not a single flat export. One fact table (`Fact_Order_Items`) at the order-line grain, surrounded by nine conformed dimensions, with declared primary keys, foreign keys, and covering indexes — the same shape you'd hand to any BI tool, not just Power BI.

---

## 🧰 Tech Stack

| Layer | Tool |
|---|---|
| Data warehouse | Microsoft SQL Server (T-SQL) |
| Modeling pattern | Medallion architecture (Bronze / Silver / Gold) + Kimball-style star schema |
| Semantic model & report | Power BI Desktop — Import mode, 32 DAX measures |
| Connectivity | Power BI ⇄ SQL Server via `Sql.Database()` native connector |
| Version control | Git / GitHub |

---

## 🏗 Architecture

```mermaid
flowchart TD
    RAW[("Raw Extracts<br/>Customers · Salesman · Products · Orders")]

    subgraph BRONZE["🥉 BRONZE — Raw Landing Zone"]
        direction LR
        B1[(Bronze.Customers)]
        B2[(Bronze.Salesman)]
        B3[(Bronze.Products)]
        B4[(Bronze.Orders)]
    end

    VAL{{"🔎 Validation.sql<br/>nulls · duplicate IDs · orphan FKs<br/>categorical drift · row counts"}}

    subgraph SILVER["🥈 SILVER — Cleansed & Conformed"]
        direction LR
        S1[(Silver.Customers)]
        S2[(Silver.Salesman)]
        S3[(Silver.Products)]
        S4[(Silver.Orders)]
    end

    subgraph GOLD["🥇 GOLD — Star Schema"]
        direction TB
        DIMS["9 dimension tables<br/>Customers · Salesman · Products<br/>Category · Department · Order<br/>Location · Shipping · Date"]
        FACT[("Fact_Order_Items<br/>180,519 rows · PK + 6 FKs")]
        DIMS --> FACT
    end

    BI["📊 Power BI Semantic Model<br/>32 DAX measures · 7 report pages"]

    RAW --> BRONZE --> VAL --> SILVER --> GOLD --> BI
```

Each arrow is a one-way trust boundary: nothing downstream ever writes back upstream, and every layer is a real, queryable set of tables — not a transient view — so any layer can be audited independently.

---

## 🌳 Repository Structure

```
supply-chain-analytics/
│
├── sql/
│   ├── ddl.sql            # Database + Bronze / Silver / Gold schema creation
│   ├── Validation.sql     # Bronze-layer data-quality profiling
│   ├── Silver.sql         # Cleansing, typing & conforming Bronze → Silver
│   └── Gold.sql           # Star schema build: dimensions, fact, keys, indexes
│
├── powerbi/
│   └── supply_chain.pbix  # Semantic model + 7-page interactive report
│
└── README.md
```

> **Execution order:** `ddl.sql` → *(bulk-load raw files into Bronze)* → `Validation.sql` → `Silver.sql` → `Gold.sql` → open `supply_chain.pbix` and refresh. Details in [How to Reproduce](#-how-to-reproduce).

---

## 🗃 Dataset

| Attribute | Detail |
|---|---|
| Schema shape | Matches the public **DataCo Smart Supply Chain** dataset (order-line grain, `Late_delivery_risk`, `Days_for_shipping_real`, `Order_Item_Profit_Ratio`, etc.) |
| Entities | Customers, Salesman, Products (with Category/Department), Orders |
| Grain of the source file | One row = one order **line item** |
| Coverage | Global — Market values span LATAM, Europe, USCA, Africa, Pacific Asia |
| Time range | `2015-01-01` → `2018-02-06` |
| Raw files | Not included in this repo — load your own copy into `Bronze.*` (see [How to Reproduce](#-how-to-reproduce)) |

---

## 🥉 Bronze Layer — Raw Landing

**`ddl.sql`** does exactly three things, on purpose: create the `SupplyChain` database, and three schemas — `Bronze`, `Silver`, `Gold` — that map 1:1 to the medallion layers. No tables are created here.

`Bronze.Customers`, `Bronze.Salesman`, `Bronze.Products`, and `Bronze.Orders` are populated separately (SSMS **Import Flat File** wizard / `BULK INSERT`) with columns kept exactly as they arrive from the source — every field lands as loosely-typed text where possible. That's intentional: **Bronze never fails a load because of a bad row.** Type safety is Silver's job.

---

## 🔎 Data Validation & Profiling

Before any cleansing logic is written, **`Validation.sql`** profiles every Bronze table the same way, so cleaning decisions in Silver are evidence-based rather than guessed:

| Check | What it catches |
|---|---|
| **Null / blank audit** | `SUM(CASE WHEN col IS NULL OR col = '' THEN 1 ELSE 0 END)` per column, run across Customers, Salesman, Products, and Orders |
| **Inconsistent categorical values** | `SELECT DISTINCT` on segment, state, category, department, shipping mode, delivery status, order status — surfaces casing/spacing drift before it reaches the model |
| **Duplicate keys** | `GROUP BY id HAVING COUNT(*) > 1` on every entity's natural key |
| **Row-count baseline** | `COUNT(*)` per Bronze table, used later to sanity-check row counts through Silver and Gold |
| **Orphan foreign keys** | `LEFT JOIN` from `Orders` to `Customers` / `Products` / `Salesman` with `TRY_CAST` on both sides, filtered to `IS NULL`, to catch order rows that reference an ID that doesn't exist |

This is the step that decided, for example, that `Customer_Segment`, `Order_Region`, and `Shipping_Mode` needed text-casing normalization, and that a handful of `Order_Item_Id` values repeat and need a dedup strategy downstream.

---

## 🥈 Silver Layer — Cleansing & Conforming

**`Silver.sql`** rebuilds each Bronze entity as a typed, deduplicated, business-ready table. The same four moves repeat across every entity: **`TRY_CAST`** to real types, **`LTRIM/RTRIM` + `ISNULL`** to close text gaps, a declared **primary key**, and a couple of entity-specific fixes.

<details>
<summary><b>👤 Customers</b> — <code>Silver.Customers</code></summary>

- `TRY_CAST` every field to its real type (`INT`, `DATE`, `FLOAT` for lat/long/zip, `NVARCHAR` for text).
- PII dropped after landing: `first_name`, `last_name`, `Email`, `Password` are removed once `full_name` is derived — they were only needed transiently.
- **Missing coordinates imputed, not dropped:** a windowed CTE computes each city's average `lat`/`long` (`AVG(...) OVER (PARTITION BY City)`) and backfills nulls from it, so no customer is lost just because geocoding failed upstream.
- `Age` is added as a **computed column** (`DATEDIFF(YEAR, Birth_date, GETDATE())`) — it recalculates automatically rather than going stale.
- `Customer_id` declared `NOT NULL` + `PRIMARY KEY`.

</details>

<details>
<summary><b>🧑‍💼 Salesman</b> — <code>Silver.Salesman</code></summary>

- Same `TRY_CAST` + trim pattern as Customers; `Commission_Rate` is typed as `DECIMAL(5,4)`.
- `Experience_Years` added as a computed column off `Hire_Date`, for the same "always current" reason as `Age`.
- `first_name`, `last_name`, `Email` dropped after `S_full_name` is built.
- `Salesman_id` declared `NOT NULL` + `PRIMARY KEY`.

</details>

<details>
<summary><b>📦 Products</b> — <code>Silver.Products</code></summary>

- `Product_price` initially lands as `DECIMAL(5,4)`, then is **re-typed to `DECIMAL(12,2)`** and re-populated from Bronze with `REPLACE(..., '$', '')` / `REPLACE(..., ',', '')` — the source price arrives as formatted currency text (`"$1,299.00"`), not a number.
- `Product_Name` is normalized to title case (`UPPER(LEFT(...,1)) + LOWER(SUBSTRING(...))`) so `"nike men's..."` and `"NIKE MEN'S..."` collapse to one consistent label.
- `Description` and `Product_status` dropped — not used downstream.
- `Product_card_id` declared `NOT NULL` + `PRIMARY KEY`.

</details>

<details>
<summary><b>🧾 Orders</b> — <code>Silver.Orders</code> (the largest and busiest transform)</summary>

- Full `TRY_CAST` pass: shipping-day counters to `TINYINT`, monetary fields to `DECIMAL(10,2)`, order/shipping dates to `DATE`.
- Payment `Type` is re-pulled from Bronze in a follow-up `UPDATE` after the initial cast, since it's categorical text (`Debit` / `Transfer` / `Payment` / `Cash`), not numeric.
- Six columns get the same title-case treatment as `Product_Name`: `type`, `Delivery_Status`, `Order_Region`, `Order_State`, `Order_Status`, `Shipping_Mode`. `Market` is upper-cased instead (it's used as a short code, e.g. `LATAM`, `USCA`).
- `Order_zip` is dropped (not used, high cardinality, low analytical value).
- **`Shipping_Delay`** is engineered: `DATEDIFF(day, order_date, shipping_date) − Days_for_shipment_scheduled` — positive values mean the order shipped later than scheduled, which is what the whole `Orders` report page is built around.
- `Order_item_id` declared `NOT NULL` + `PRIMARY KEY` — the grain stays at **order line item**, not order header, all the way through.

</details>

---

## 🥇 Gold Layer — Star Schema

**`Gold.sql`** turns the four Silver tables into a proper dimensional model: **one fact, nine dimensions**, wired together with declared foreign keys and covering indexes.

### Dimension tables

| Table | Grain | Source | Notes |
|---|---|---|---|
| `Dim_Customers` | 1 row / customer | `Silver.Customers` | Direct carry-over, PK on `Customer_id` |
| `Dim_Salesman` | 1 row / salesperson | `Silver.Salesman` | Direct carry-over, PK on `Salesman_id` |
| `Dim_Products` | 1 row / product | `Silver.Products` | Slimmed to `Product_card_id`, `Product_name`, `Product_price`, `Category_id` |
| `Dim_Category` | 1 row / category | `Silver.Products` (`DISTINCT`) | Denormalized out of the product staging table |
| `Dim_Department` | 1 row / department | `Silver.Products` (`DISTINCT`) | Same idea, one level up |
| `Dim_Order` | 1 row / order header | `Silver.Orders` (`DISTINCT`) | Order-level attributes (status, order/ship date) collapsed off the line-item grain |
| `Dim_Location` | Market / Region / State combo | `Silver.Orders` | Surrogate key via `ROW_NUMBER()` |
| `Dim_Shipping` | Mode / Delivery Status / Payment Type combo | `Silver.Orders` | Surrogate key via `ROW_NUMBER()` |
| `Dim_Date` | 1 row / calendar day | Generated | See below |

### Fact table

**`Fact_Order_Items`** stays at the same grain as `Silver.Orders` — one row per order line item — and carries the measures the whole report is built on: `Total`, `Quantity`, `Discount`, `Profit_Ratio`, `Benefit_per_order`, plus the shipping-performance fields (`Days_for_shipping_real`, `Days_for_shipment_scheduled`, `Shipping_Delay`, `Late_delivery_risk`). It holds foreign keys to `Customers`, `Salesman`, `Products`, `Order`, `Location`, and `Shipping` — six relationships radiating from one table, the textbook star shape.

### `Dim_Date` — built, not imported

There's no calendar table lying around, so `Gold.sql` generates one: it reads `MIN(order_date)` / `MAX(shipping_date)` off `Silver.Orders` to find the exact range the fact table needs, then a `WHILE` loop inserts one row per day — year, quarter, month name, day name, a weekend flag, and a season bucket — so every date in the warehouse (order dates *and* shipping dates) has a matching row.

### Keys & indexes

Every dimension gets a declared `PRIMARY KEY`; the fact table gets six `FOREIGN KEY` constraints pointing back at them, plus `Dim_Order` has two more pointing at `Dim_Date` (order date and shipping date). Non-clustered indexes are added on every foreign-key column on the fact table (`IX_Fact_CustomerId`, `IX_Fact_ProductCardId`, `IX_Fact_LocationKey`, …) so Power BI's `Import`-mode refresh and any ad-hoc `JOIN` stay fast as the fact table grows.

> **Note on grain:** the fact table doesn't carry a direct date key — `order_date` / `shipping_date` live on `Dim_Order`, one hop away. That's deliberate: those dates are order-level attributes, not line-item-level, so storing them once per order (not once per line item) avoids repeating the same date thousands of times. The trade-off is one extra join (`Fact → Dim_Order → Dim_Date`) for any time-based analysis — the Power BI model's relationships absorb that hop so report authors never see it.

---

## 🕸 Star Schema Diagram

```mermaid
erDiagram
    DIM_CUSTOMERS ||--o{ FACT_ORDER_ITEMS : places
    DIM_SALESMAN  ||--o{ FACT_ORDER_ITEMS : sells
    DIM_PRODUCTS  ||--o{ FACT_ORDER_ITEMS : contains
    DIM_ORDER     ||--o{ FACT_ORDER_ITEMS : groups
    DIM_LOCATION  ||--o{ FACT_ORDER_ITEMS : "ships to"
    DIM_SHIPPING  ||--o{ FACT_ORDER_ITEMS : "ships via"
    DIM_CATEGORY   ||--o{ DIM_PRODUCTS : classifies
    DIM_DEPARTMENT ||--o{ DIM_CATEGORY : groups
    DIM_DATE ||--o{ DIM_ORDER : "order date"
    DIM_DATE ||--o{ DIM_ORDER : "shipping date"

    DIM_CUSTOMERS {
        int Customer_id PK
        string full_name
        string Segment
        string City
        string state
        int Age
        string Age_Group
    }
    DIM_SALESMAN {
        int Salesman_id PK
        string S_full_name
        string Market
        string Region
        decimal Commission_Rate
        int Experience_Years
    }
    DIM_PRODUCTS {
        int Product_card_id PK
        string Product_name
        decimal Product_price
        int Category_id FK
    }
    DIM_CATEGORY {
        int Category_id PK
        string Category_name
        int Department_id FK
    }
    DIM_DEPARTMENT {
        int Department_id PK
        string Department_name
    }
    DIM_ORDER {
        int Order_id PK
        string Order_Status
        int Order_Date_Key FK
        int Shipping_Date_Key FK
    }
    DIM_LOCATION {
        int Location_Key PK
        string Market
        string Order_Region
        string Order_State
    }
    DIM_SHIPPING {
        int Shipping_Key PK
        string Shipping_Mode
        string Delivery_Status
        string Payment_Type
    }
    DIM_DATE {
        int datekey PK
        date full_date
        int year
        string season
    }
    FACT_ORDER_ITEMS {
        int Order_item_id PK
        int Order_id FK
        int Customer_id FK
        int Salesman_id FK
        int Product_card_id FK
        int Location_Key FK
        int Shipping_Key FK
        int Quantity
        decimal Total
        decimal Discount
        decimal Profit_Ratio
    }
```

---

## 📊 Power BI Report

`powerbi/supply_chain.pbix` connects to the **Gold** schema in Import mode and ships as a 7-page report:

| # | Page | What's on it |
|---|---|---|
| 1 | **Home Page** | Cover page — tagline, headline KPI (384K products sold), navigation buttons into the rest of the report |
| 2 | **Overview** | Total Sales / Orders / Customers / Active Salesmen / Profit Margin % / AOV cards, monthly sales trend vs. last year, sales by salesman and by product, order-status donut |
| 3 | **Customers** | Repeat Customers, Average Customer Value, repeat buyers by age group, segment donut, state-level map, top customers by order count |
| 4 | **Salesman** | Average Sales per Salesman, Average Experience, Average Commission Rate, regional map, ranked performance table, sales-vs-experience combo chart |
| 5 | **Orders** | Late Delivery Rate %, Average Shipping Delay, Average Days for Shipping, seasonal order/late-delivery trend, delivery-status breakdown, region-level shipping-delay table |
| 6 | **Products** | Total Sold / Active Product Count, Average Discount, Average Price, Department × Category pivot (sales & margin), top products by quantity and by sales |
| 7 | **Insight & Recommendation** | Narrative executive summary and 10 strategic recommendations synthesized from the six pages above |

## 📸 Report Screenshots
<img width="1162" height="640" alt="image" src="https://github.com/user-attachments/assets/4ce2c988-55d7-43bd-ade2-8c5d9ca5380a" />
<img width="1157" height="632" alt="image" src="https://github.com/user-attachments/assets/34003d1e-00e0-43b1-b22b-a9dfca9a1be5" />
<img width="1160" height="631" alt="image" src="https://github.com/user-attachments/assets/3137a3c7-c9fa-4ace-8955-5a18d2d4048d" />
<img width="1155" height="630" alt="image" src="https://github.com/user-attachments/assets/4f85c6b8-1ebc-4686-a9bf-597ba57ac95a" />
<img width="1157" height="635" alt="image" src="https://github.com/user-attachments/assets/cbf96da1-9dc5-4b29-8fc4-2c7de85d717b" />


### DAX measures

32 measures live in a dedicated `Measures` table, organized around six themes:

<details>
<summary><b>💰 Sales & profitability</b></summary>

```dax
Total Sales            = SUM('Gold Fact_Order_Items'[Total])
Total Profit            = SUM('Gold Fact_Order_Items'[Benefit_per_order])
Profit Margin %         = DIVIDE([Total Profit], [Total Sales], 0)
Average Order Value     = DIVIDE([Total Sales], [Total Orders], 0)
Average Profit Ratio    = AVERAGE('Gold Fact_Order_Items'[Profit_Ratio])
Average Discount Per Order = AVERAGE('Gold Fact_Order_Items'[Discount])
```
</details>

<details>
<summary><b>📈 Time intelligence (YoY)</b></summary>

```dax
Ly Sales      = CALCULATE([Total Sales], SAMEPERIODLASTYEAR('Gold Dim_Date'[full_date]), REMOVEFILTERS('Gold Dim_Date'))
Sales YoY %   = DIVIDE([Total Sales] - [Ly Sales], [Ly Sales], 0)
Orders Last Year = CALCULATE([Total Orders], SAMEPERIODLASTYEAR('Gold Dim_Date'[full_date]), REMOVEFILTERS('Gold Dim_Date'))
Orders YoY %  = DIVIDE([Total Orders] - [Orders Last Year], [Orders Last Year], 0)
Customers Last Year = CALCULATE([Total Customers], SAMEPERIODLASTYEAR('Gold Dim_Date'[full_date].[Date]))
Customers YoY % = DIVIDE([Total Customers] - [Customers Last Year], [Customers Last Year], 0)
```
Two more format the trend for the card visuals: **`Sales YoY % Format`** returns `▲`/`▼` based on sign, and **`YoY Color`** returns a hex color (neon green / red) for conditional formatting on a dark theme.
</details>

<details>
<summary><b>🚚 Orders & fulfillment</b></summary>

```dax
Total Orders           = DISTINCTCOUNT('Gold Fact_Order_Items'[Order_id])
Late Delivery Rate %   = DIVIDE(CALCULATE([Total Orders], 'Gold Dim_Shipping'[Delivery_Status] = "Late delivery"), [Total Orders], 0)
Average Shipping Delay = AVERAGE('Gold Fact_Order_Items'[Shipping_Delay])
Average Days for Shipping = AVERAGE('Gold Fact_Order_Items'[Days_for_shipping_real])
```
`Order Status Group` (a measure, using `SELECTEDVALUE`) buckets raw order statuses into **Complete / In Progress / Canceled-Fraud / Closed / Other** for the status donut.
</details>

<details>
<summary><b>👥 Customers</b></summary>

```dax
Total Customers        = DISTINCTCOUNT('Gold Fact_Order_Items'[Customer_id])
Repeat Customers       = CALCULATE(DISTINCTCOUNT('Gold Fact_Order_Items'[Customer_id]),
                              FILTER(VALUES('Gold Fact_Order_Items'[Customer_id]),
                                  CALCULATE(DISTINCTCOUNT('Gold Fact_Order_Items'[Order_id])) > 1))
Repeat Customers %     = DIVIDE([Repeat Customers], [Total Customers], 0)
Average Customer Value = DIVIDE([Total Sales], [Total Customers], 0)
```
</details>

<details>
<summary><b>🧑‍💼 Sales team</b></summary>

```dax
Active Salesmen             = DISTINCTCOUNT('Gold Fact_Order_Items'[Salesman_id])
Average Sales per Salesman  = DIVIDE([Total Sales], [Active Salesmen], 0)
Average Commission Rate     = AVERAGE('Gold Dim_Salesman'[Commission_Rate])
Average Experience Years    = AVERAGE('Gold Dim_Salesman'[Experience_Years])
Sales per Commission Point  = DIVIDE([Total Sales], AVERAGE('Gold Dim_Salesman'[Commission_Rate]), 0)
```
</details>

<details>
<summary><b>📦 Products</b></summary>

```dax
Total Sold Product   = SUM('Gold Fact_Order_Items'[Quantity])
Average Product Price = AVERAGE('Gold Dim_Products'[Product_price])
Active Product Count = DISTINCTCOUNT('Gold Dim_Products'[Product_card_id])
```
</details>

Two **calculated columns** sit alongside the measures: `Age Group` on `Dim_Customers` (buckets into Children / Youth / Adults / Seniors) and `order group status` on `Dim_Order` (the same Complete/In Progress/Canceled-Fraud/Closed/Other bucketing, materialized instead of computed on the fly, for use as a slicer field).

A final Power Query step on `Dim_Shipping` cleans `Shipping_Mode` a second time — see [Design Decisions](#-design-decisions) for why.

---

## 💡 Executive Insights & Recommendations

*Summarized from the report's own **Insight & Recommendation** page.*

**What the data shows:**

- Total Sales reached **$32.93M** (**+37.96% YoY**) on **65.75K orders** (**+45.72% YoY**) — strong top-line growth.
- **Late Delivery Rate sits at 54.82%** — the single biggest operational red flag in the dataset.
- **56.98%** of customers are repeat buyers (11.77K people), and the **Consumer** segment drives 52% of that.
- **Adults** are the largest repeat-buyer age group (6.9K), ahead of **Youth** (4.2K); **Seniors** lag far behind (0.7K).
- **Technology** has the highest average unit price (**$735**) but low volume (~1K units); **Fan Shop** and **Apparel** drive volume instead (98K+ units).
- **Winter** is peak order season (18K orders) — and it coincides with the highest late-delivery rate (~55%).
- Sales-rep performance varies widely: top performer **Michael Williams** generated **$103K** with 5 years of experience, while some 7-year reps trail at **$66–67K** — tenure alone doesn't predict output.
- Over **14K orders** are stuck in **Pending Payment** status, even though most completed orders pay by Debit or Transfer.
- Average discount per order is **$20.66** against an AOV of **$500.79**, netting a **12.05%** profit margin.

<details>
<summary><b>📋 10 strategic recommendations</b></summary>

1. **Capitalize on growth** — double down on marketing toward the high-margin segments sustaining the current YoY momentum.
2. **Overhaul logistics & carrier SLAs** — target cutting the late-delivery rate from 54.82% to below 15%.
3. **Launch segment loyalty programs**, starting with Consumer, to push Average Customer Value past $1.59K.
4. **Run targeted demographic campaigns** toward Adults and Youth; rethink senior-targeted offers.
5. **Cross-sell and bundle** high-ticket Technology items with fast movers in Fan Shop and Apparel.
6. **Plan Winter capacity proactively** — secure extra warehouse and flexible shipping capacity ahead of the seasonal peak.
7. **Move to performance-based compensation** rather than a seniority-weighted commission structure.
8. **Automate payment reminders** (SMS/email) to convert the 14K pending-payment backlog into completed sales.
9. **Guarantee stock availability** for top categories such as Camping & Hiking and Cardio Equipment.
10. **Introduce threshold-based discounting**, tying discounts to a minimum purchase amount to protect margin and lift AOV.

</details>

---

## 🛠 Known Limitations & Roadmap

Documenting these here on purpose — they're real findings from profiling the Gold layer, not hypotheticals, and they're the next things to fix:

- **`Dim_Location` and `Dim_Shipping` aren't deduplicated.** Both use `SELECT DISTINCT` combined with `ROW_NUMBER() OVER (ORDER BY ...)` to mint a surrogate key. In T-SQL, the window function is evaluated **before** `DISTINCT` removes duplicate rows — and since `ROW_NUMBER()` is already unique per source row, `DISTINCT` has nothing left to collapse. Both dimensions end up with one row per fact row (180,519) instead of one row per unique attribute combination. Filtering and aggregation are still correct (each surrogate key still points to a row with the right attributes), but the tables are far larger than they need to be. **Fix:** deduplicate first — a `GROUP BY` or a `SELECT DISTINCT` in a subquery — then apply `ROW_NUMBER()` to the already-deduplicated set.
- **`Market` has 17 raw distinct values that only represent ~6 real regions** (e.g. `US & CANADA`, `US AND CANADA`, `U.S.-CANADA`, and `USCA` are the same market). A lookup/mapping table would consolidate these cleanly instead of relying on `UPPER()` alone.
- **`Dim_Category` has 51 rows for 50 distinct category names** — one name is reused under two different IDs upstream, worth a follow-up check against the source system.
- **Payment `Type`** arrives as categorical text (`Debit`/`Transfer`/`Payment`/`Cash`) but is initially cast with `TRY_CAST(... AS int)`, then corrected in a follow-up `UPDATE` from Bronze. Simplifying this to a single, direct string cast in the initial `SELECT INTO` would remove a step.

---

## 🧠 Design Decisions

| Decision | Why |
|---|---|
| **Three-layer medallion instead of one big transform** | Bronze never rejects a row, so ingestion is never the reason a load fails. Silver is where every type/format decision lives, in one place, instead of scattered across report-level Power Query steps. Gold is the only layer the BI tool ever touches. |
| **Computed columns for `Age` and `Experience_Years`** | Both are derived from a birth/hire date that never changes, so they're defined as SQL Server computed columns rather than static values — they stay correct without a nightly recompute job. |
| **Surrogate keys for `Location` and `Shipping` instead of natural keys** | `Market + Region + State` and `Shipping Mode + Delivery Status + Payment Type` are each awkward, multi-column natural keys. A single-column surrogate key keeps the fact table's foreign keys simple integers — worth doing even though the current implementation needs the fix noted above. |
| **`Dim_Date` generated with a loop, scoped to the fact table's actual date range** | Simple to read and guarantees full coverage of every order and shipping date without guessing a hardcoded start/end year. Trade-off: a row-by-row `WHILE` loop is slower than a set-based numbers-table generator — acceptable here since the date range is a few years, not decades. |
| **Fact table has no direct date key** | Order date and shipping date are order-level facts, not line-item-level, so they're stored once per order on `Dim_Order` rather than repeated on every line item. Time-based analysis takes one extra join hop (`Fact → Dim_Order → Dim_Date`), which the Power BI relationship graph handles transparently. |
| **`Shipping_Mode` is cleaned twice — once in T-SQL, once in Power Query** | The Silver-layer title-casing pass closes most inconsistencies, but a handful of values still carried non-breaking spaces / stray whitespace that survived `LTRIM`/`RTRIM`. A Power Query step (`Text.Clean` + keyword matching) collapses the remaining variants (`"1st Class"`, `"First Class"` → `First`, etc.) into four canonical labels for reporting, without altering the underlying Gold table. |

---

## 🚀 How to Reproduce

**Prerequisites:** SQL Server 2019+ (or Azure SQL), SSMS or Azure Data Studio, Power BI Desktop.

1. **Create the database and schemas**
   ```sql
   -- run sql/ddl.sql
   ```
2. **Load the raw source files into Bronze** — via SSMS's *Import Flat File* wizard or `BULK INSERT`, one load per entity: `Bronze.Customers`, `Bronze.Salesman`, `Bronze.Products`, `Bronze.Orders`. (Not scripted here on purpose — Bronze intentionally keeps the loosest possible typing, which the import wizard infers automatically.)
3. **Profile the raw data (optional but recommended)**
   ```sql
   -- run sql/Validation.sql
   ```
4. **Build the Silver layer**
   ```sql
   -- run sql/Silver.sql
   ```
5. **Build the Gold star schema**
   ```sql
   -- run sql/Gold.sql
   ```
6. **Open the report**
   Open `powerbi/supply_chain.pbix` in Power BI Desktop → **Transform Data → Data Source Settings** → point the SQL Server connection at your own instance/database → **Refresh**.

---

## 📜 License

Built for portfolio and learning purposes. The dataset schema follows the publicly available **DataCo Smart Supply Chain** dataset structure; raw source files are not redistributed in this repository.

⭐ If this was useful as a reference for your own Bronze/Silver/Gold + Power BI build, a star is appreciated.
