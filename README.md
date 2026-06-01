# Food Ordering Platform — Data Warehousing & Business Intelligence System

A comprehensive Data Warehousing and Business Intelligence (DWBI) solution for analyzing an online food ordering platform operating across 5 cities in Israel. This project implements a complete ETL pipeline using SQL Server and SSIS to transform raw transactional OLTP data into a structured data warehouse optimized for analytics.

## 📋 Project Overview

This project was developed as part of an IT Data Warehousing and Business Intelligence assignment (IT3021). It demonstrates best practices in:

- **Star Schema Design:** Denormalized dimension tables with a central fact table for efficient analytics
- **Slowly Changing Dimensions (SCD):** Type 2 implementation on Dim_Member for monthly budget history tracking
- **ETL Operations:** Three SQL Server Integration Services (SSIS) packages for automated data loading
- **Data Transformation:** Complex transformations from multiple source types (SQL Server and CSV)
- **Accumulating Facts:** Tracking order fulfillment lifecycle and processing time

## 📊 Architecture

### Database Design

The solution uses a **Star Schema** architecture with the following components:

#### Dimension Tables

**Dim_Date** — Time period analysis (year, quarter, month, day) — Static  
Covers all 366 days of the year 2020 with pre-calculated date attributes

**Dim_Member** — Registered member details with **SCD Type 2** (tracks monthly budget changes over time)  
Captures member name, city, email, gender, and monthly spending budget  
Maintains effective dates and is_current flag for historical accuracy

**Dim_Restaurant** — Restaurant and location information — SCD Type 1  
Captures restaurant name, type, city, and commission percentage

**Dim_Meal** — Menu item details — SCD Type 1  
Captures meal name, price, serve type, meal type, and hot/cold indicator

#### Fact Table

**Fact_Orders** — Accumulating fact table capturing the food order lifecycle

- Grain: one row per meal item per order
- Measures: meal price, total order amount, commission earned
- Links to all four dimension tables via surrogate keys
- Accumulating columns track order creation and fulfillment timestamps
- Allows tracking of order processing time from load to completion

#### Data Sources

Raw data is sourced from:

- `orders.csv` — 36,000 food orders
- `order_details.csv` — 70,577 order line items
- `members.csv` — 200 registered members (SCD Type 2 source, CSV flat file)
- `meals.csv` — 350 menu items
- `restaurants.csv` — 30 restaurants
- `cities.csv` — 5 cities
- `meal_types.csv` — Meal type lookup
- `serve_types.csv` — Serve type lookup
- `restaurant_types.csv` — Restaurant type lookup
- `monthly_member_totals.csv` — Monthly member statistics

## 🗂️ Project Structure

```
food-ordering-data-warehouse/
├── README.md
├── Documentation/
│   ├── DWBI_Assignment_01.pdf          # DW design, ETL, and architecture documentation
│   └── DWBI_Assignment_02.pdf          # SSAS cube, Excel OLAP, and Power BI documentation
├── CSVSources/
│   ├── orders.csv
│   ├── order_details.csv
│   ├── members.csv
│   ├── meals.csv
│   ├── restaurants.csv
│   ├── cities.csv
│   ├── meal_types.csv
│   ├── serve_types.csv
│   ├── restaurant_types.csv
│   └── monthly_member_totals.csv
├── SQL Queries/
│   ├── analysis_queries.sql            # Business analysis queries
│   ├── verify_row_counts.sql           # Row count verification after ETL
│   ├── verify_fact_table.sql           # Fact table join and integrity checks
│   └── staging_tables.sql              # Source data preview queries
├── SchemaDesign/
│   └── Star_schema.png                 # Star schema diagram
├── Dashboards/
│   ├── Matrix.png
│   ├── DrillDown.png
│   ├── Slice.png
│   ├── Drill through summary.png
│   └── Drill through detail.png
└── FoodOrderingETL/                    # SSIS Project
    └── FoodOrderingETL/
        ├── LoadDimensions.dtsx         # Load all four dimension tables
        ├── LoadFact.dtsx               # Load Fact_Orders with surrogate keys
        ├── UpdateAccumFact.dtsx        # Update accumulating fact columns
        ├── FoodOrderingETL.dtproj      # Visual Studio SSIS project file
        └── bin/Development/
            └── FoodOrderingETL.ispac   # Compiled SSIS package
```

## 🚀 Setup Instructions

### Prerequisites

- SQL Server 2022
- SQL Server Management Studio (SSMS)
- Visual Studio 2022 with SQL Server Data Tools (SSDT)
- SQL Server Integration Services (SSIS)

### Step 1: Create the Source Database

Create a new database named `FoodOrderingOLTP` and load all CSV files from the `CSVSources/` folder using BULK INSERT in SSMS.

### Step 2: Create the Data Warehouse

Create a new database named `FoodOrderingDW` and build all dimension and fact tables with correct data types, IDENTITY surrogate keys, and foreign key constraints.

Populate `Dim_Date` using a WHILE loop to generate all 366 date records covering the full year 2020.

### Step 3: Configure SSIS Packages

1. Open `FoodOrderingETL/FoodOrderingETL.sln` in Visual Studio 2022
2. Update the three connection managers:
   - `FoodOrderingOLTP` — SQL Server OLTP source database
   - `FoodOrderingDW` — SQL Server data warehouse database
   - `members_csv` — local file path to `CSVSources/members.csv`

### Step 4: Run ETL Packages

Execute SSIS packages in the following order:

**LoadDimensions.dtsx**
- Loads Dim_Restaurant from SQL Server (JOIN restaurants + types + cities)
- Loads Dim_Meal from SQL Server (JOIN meals + serve_types + meal_types)
- Loads Dim_Member from members.csv with SCD Type 2 columns (effective_date, expiry_date, is_current)

**LoadFact.dtsx**
- Reads order_details JOIN orders JOIN meals from FoodOrderingOLTP
- Converts order_date from NVARCHAR to DATE using Data Conversion transformation
- Resolves all four surrogate keys via Lookup transformations
- Calculates commission_earned and accm_txn_create_time via Derived Column
- Loads 70,577 rows into Fact_Orders

**UpdateAccumFact.dtsx** (Run after LoadFact)
- Reads 500 completion records from OrderCompletions table
- Updates Fact_Orders with accm_txn_complete_time and txn_process_time_hours

## 📈 Key Features

### Star Schema Benefits
- ✅ Denormalized design for fast analytical query performance
- ✅ Minimal joins required between fact and dimension tables
- ✅ Clear dimension hierarchies for OLAP drill-down

### Data Quality
- ✅ Surrogate keys via IDENTITY(1,1) prevent duplicate dimension records
- ✅ Foreign key constraints on Fact_Orders enforce referential integrity
- ✅ Lookup error outputs redirect unmatched rows without failing the pipeline
- ✅ Zero broken foreign key references verified after ETL load

### Historical Tracking
- ✅ SCD Type 2 on Dim_Member tracks monthly_budget changes over time
- ✅ effective_date, expiry_date, and is_current columns for full version history
- ✅ Lookup filtered on is_current = 1 to always match the active member record

### Accumulating Facts
- ✅ Tracks order lifecycle from DW load to fulfillment
- ✅ accm_txn_create_time set on initial load via Derived Column transformation
- ✅ accm_txn_complete_time updated by a separate SSIS package
- ✅ txn_process_time_hours calculated using DATEDIFF (avg ~82 hours, range 26–143)

## 📝 Sample Queries

### Query 1: Total Sales by City

```sql
SELECT
    dr.city,
    SUM(f.total_order_amount) AS total_sales
FROM Fact_Orders f
JOIN Dim_Restaurant dr ON f.restaurant_sk = dr.restaurant_sk
GROUP BY dr.city
ORDER BY total_sales DESC;
```

### Query 2: Commission Earned by Restaurant Type

```sql
SELECT
    dr.restaurant_type,
    SUM(f.commission_earned) AS total_commission
FROM Fact_Orders f
JOIN Dim_Restaurant dr ON f.restaurant_sk = dr.restaurant_sk
GROUP BY dr.restaurant_type
ORDER BY total_commission DESC;
```

### Query 3: Top Spending Members

```sql
SELECT
    dm.full_name,
    SUM(f.total_order_amount) AS total_spent
FROM Fact_Orders f
JOIN Dim_Member dm ON f.member_sk = dm.member_sk
WHERE dm.is_current = 1
GROUP BY dm.full_name
ORDER BY total_spent DESC;
```

### Query 4: Accumulating Fact Summary

```sql
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN accm_txn_complete_time IS NOT NULL THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN accm_txn_complete_time IS NULL THEN 1 ELSE 0 END) AS pending_orders,
    AVG(txn_process_time_hours) AS avg_process_hours,
    MIN(txn_process_time_hours) AS min_hours,
    MAX(txn_process_time_hours) AS max_hours
FROM Fact_Orders;
```

## 📚 Data Dictionary

### Dim_Date Table

| Column | Type | Description |
|--------|------|-------------|
| date_sk | INT | Surrogate key (YYYYMMDD format) |
| full_date | DATE | Full date value |
| day_of_month | INT | Day number (1–31) |
| day_name | VARCHAR(20) | Day name (e.g., Monday) |
| week_number | INT | Week of year |
| month_number | INT | Month (1–12) |
| month_name | VARCHAR(20) | Month name (e.g., January) |
| quarter | INT | Quarter (1–4) |
| year | INT | Year (2020) |

### Dim_Member Table (SCD Type 2)

| Column | Type | Description |
|--------|------|-------------|
| member_sk | INT | Surrogate key (identity) |
| member_id | INT | Natural key from source |
| first_name | VARCHAR(100) | Member first name |
| surname | VARCHAR(100) | Member surname |
| full_name | VARCHAR(200) | Derived: first_name + surname |
| gender | CHAR(1) | M = Male · F = Female |
| email | VARCHAR(200) | Email address |
| city | VARCHAR(100) | City name (resolved via Lookup) |
| monthly_budget | DECIMAL(10,2) | Monthly spending budget — tracked by SCD Type 2 |
| effective_date | DATE | When this record version became active |
| expiry_date | DATE | When this version expired (NULL = still current) |
| is_current | BIT | 1 = current · 0 = historical |

### Dim_Restaurant Table

| Column | Type | Description |
|--------|------|-------------|
| restaurant_sk | INT | Surrogate key (identity) |
| restaurant_id | INT | Natural key from source |
| restaurant_name | VARCHAR(100) | Restaurant name |
| restaurant_type | VARCHAR(50) | Type of cuisine |
| city | VARCHAR(100) | City location |
| commission_pct | DECIMAL(10,4) | Platform commission percentage |

### Dim_Meal Table

| Column | Type | Description |
|--------|------|-------------|
| meal_sk | INT | Surrogate key (identity) |
| meal_id | INT | Natural key from source |
| meal_name | VARCHAR(100) | Meal name |
| price | DECIMAL(10,2) | Meal price |
| hot_cold | VARCHAR(10) | Hot or Cold |
| serve_type | VARCHAR(50) | How the meal is served |
| meal_type | VARCHAR(50) | Type of meal |

### Fact_Orders Table

| Column | Type | Description |
|--------|------|-------------|
| order_sk | INT | Surrogate key (identity) |
| date_sk | INT | FK to Dim_Date |
| member_sk | INT | FK to Dim_Member |
| restaurant_sk | INT | FK to Dim_Restaurant |
| meal_sk | INT | FK to Dim_Meal |
| order_id | INT | Natural key from source |
| meal_price | DECIMAL(10,2) | Price of the individual meal item |
| total_order_amount | DECIMAL(10,2) | Total value of the entire order |
| commission_earned | DECIMAL(10,2) | meal_price × commission_pct |
| accm_txn_create_time | DATETIME | Timestamp when row was loaded into DW |
| accm_txn_complete_time | DATETIME | Timestamp when order was fulfilled (NULL until updated) |
| txn_process_time_hours | DECIMAL(10,2) | Hours between creation and completion |

## 🔍 Analysis Use Cases

This data warehouse supports:

**Sales Analytics**
- Total revenue by city, restaurant, and meal type
- Monthly and quarterly sales trends
- Commission earned per restaurant

**Member Behaviour**
- Top spending members
- Member budget vs actual spending comparison
- Historical budget tracking via SCD Type 2

**Operational Metrics**
- Order fulfillment time tracking via accumulating fact
- Average processing hours per order
- Pending vs completed order counts

## 📋 ETL Package Details

### LoadDimensions.dtsx
- **Purpose:** Populates all four dimension tables in the correct order
- **Sources:** FoodOrderingOLTP SQL Server database and members.csv flat file
- **Targets:** Dim_Restaurant, Dim_Meal, Dim_Member
- **Key Logic:** SCD Type 2 handling for Dim_Member — Derived Column sets effective_date = GETDATE() and is_current = TRUE for all new records

### LoadFact.dtsx
- **Purpose:** Loads the central Fact_Orders table with surrogate keys
- **Source:** FoodOrderingOLTP — order_details JOIN orders JOIN meals
- **Target:** Fact_Orders (70,577 rows)
- **Transformations:** Data Conversion (order_date) · 4 Lookup transforms · Derived Column (commission_earned, accm_txn_create_time)

### UpdateAccumFact.dtsx
- **Purpose:** Updates accumulating fact columns for completed orders
- **Source:** OrderCompletions table (500 records)
- **Target:** Fact_Orders — UPDATE existing rows
- **Logic:** Sets accm_txn_complete_time and calculates txn_process_time_hours using DATEDIFF

## 🛠️ Troubleshooting

**Package execution issues**
- Verify all three connection manager settings in Visual Studio
- Always run LoadDimensions.dtsx before LoadFact.dtsx
- Check that both FoodOrderingOLTP and FoodOrderingDW databases exist before running any package

**Data validation**
- Run `SQL Queries/verify_row_counts.sql` to confirm all tables loaded correctly
- Expected counts: Dim_Date 366 · Dim_Member 200 · Dim_Restaurant 30 · Dim_Meal 350 · Fact_Orders 70,577
- Run `SQL Queries/verify_fact_table.sql` to check for broken foreign key references

**CSV loading issues**
- Ensure CSV files are saved as UTF-8 or ANSI (Latin I) encoding
- Update the members_csv connection manager path to match your local machine

## 📖 References

- Dataset: [Restaurants, Customers & Orders — Kaggle](https://www.kaggle.com/datasets/vainero/restaurants-customers-orders-dataset)
- Schema: Star schema with SCD Type 2 dimensions 
- Tools: SQL Server 2022 · SSIS · SSAS · Power BI · Visual Studio 2022
- Course: IT3021 — Data Warehousing and Business Intelligence | SLIIT

## 📄 License

This project was created for academic purposes as part of IT3021 coursework.


Last Updated: June 2026

For questions or issues, refer to the SQL queries in the `SQL Queries/` folder or the full documentation in `Documentation/`.
