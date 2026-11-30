# 🍔 Food Delivery Data Analysis

🔗 **Repo:** [github.com/akhilravipati019/Food_Delivery_Data_Analysis](https://github.com/akhilravipati019/Food_Delivery_Data_Analysis)

An end-to-end SQL analytics project on a simulated food-delivery platform (think Swiggy/Zomato-style operations), covering customers, restaurants, riders, orders, and deliveries. The project includes the raw dataset, a relational schema, an ER diagram, and 16 business-driven SQL queries answering real operational questions — customer behavior, restaurant performance, rider efficiency, and revenue segmentation.

---

## 📁 Repository Structure

```
Food_Delivery_Data_Analysis/
│
├── data/
│   ├── customers.csv        # Customer profiles & registration dates
│   ├── restaurants.csv      # Restaurant details, city, opening hours
│   ├── riders.csv           # Delivery rider profiles & sign-up dates
│   ├── orders.csv           # Order-level transactions
│   └── deliveries.csv       # Delivery outcomes linked to orders
│
├── sql/
│   ├── schema.sql           # Table definitions, keys & constraints
│   └── queries.sql          # 16 business questions solved in SQL
│
├── ER_diagram.png           # Entity-relationship diagram of the schema (shown below)
└── README.md
```

---

## 🗄️ Dataset Overview

| Table | Rows | Key Columns |
|---|---|---|
| `customers` | 10,458 | `customer_id` (PK), `customer_name`, `reg_date` |
| `restaurants` | 1,193 | `restaurant_id` (PK), `restaurant_name`, `city`, `opening_hours` |
| `riders` | 856 | `rider_id` (PK), `rider_name`, `sign_up_date` |
| `orders` | 795,280 | `order_id` (PK), `customer_id` (FK), `restaurant_id` (FK), `order_item`, `order_date`, `order_time`, `total_amount`, `order_status` |
| `deliveries` | 795,280 | `delivery_id` (PK), `order_id` (FK), `rider_id` (FK), `delivery_time`, `delivery_status` |

**Relationships**
- One customer → many orders
- One restaurant → many orders
- One order → exactly one delivery
- One rider → many deliveries

### 📐 ER Diagram

![ER Diagram](ER_diagram.png)

### ✅ Data Quality Notes
The dataset was validated for cleanliness before analysis:
- No missing values or duplicate primary keys across any table
- 100% referential integrity (`orders` ↔ `customers`/`restaurants`, `deliveries` ↔ `orders`/`riders`)
- `order_status` and `delivery_status` agree on every row
- No orders placed before customer registration; no deliveries before rider sign-up
- All delivery times fall within a realistic 2–60 minute window of the order time
- All orders fall within their restaurant's stated opening hours

**Known caveat:** cancelled orders still carry a completed `delivery_time` and assigned `rider_id`, which is logically inconsistent (a cancelled order shouldn't have a finished delivery). Additionally, `total_amount` does not correlate with `order_item` — pricing appears randomly generated rather than tied to a fixed menu, indicating this is a synthetic dataset intended for practice/analysis rather than a real transactional log.

---

## 🔍 Business Questions Answered

The `sql/queries.sql` file solves the following problems using joins, window functions (`RANK`, `DENSE_RANK`, `LAG`), CTEs, and conditional aggregation:

1. Top 3 most frequently ordered dishes by a specific customer (last 1 year)
2. Peak ordering time slots (2-hour intervals)
3. Average order value for high-frequency customers
4. High-value customers (lifetime spend > ₹100K)
5. Restaurant revenue ranking within each city
6. Highest-revenue restaurant per city, ranked globally
7. Most popular dish per city
8. Customer churn — active in 2024, inactive in 2025
9. Year-over-year cancellation rate comparison per restaurant
10. Average delivery time per rider
11. Monthly restaurant growth ratio (order volume MoM)
12. Customer segmentation (Gold vs. Silver by spend)
13. Rider monthly earnings (8% commission model)
14. Rider star-rating distribution based on delivery speed
15. Peak order day of the week per restaurant
16. Customer lifetime value (CLV)

---

## 🛠️ Tools & Concepts Used
- **SQL** (window functions, CTEs, subqueries, conditional aggregation, date/time functions)
- Relational data modeling & ER diagramming
- Data quality / integrity validation

---

## 🚀 How to Use
1. Create the schema using `sql/schema.sql`
2. Load the CSVs from `data/` into their respective tables
3. Run the queries in `sql/queries.sql` against your database (MySQL syntax)

---

## 📌 Notes
This project is built on a synthetically generated dataset for learning and portfolio purposes. Figures (amounts, timings, ratings) are illustrative and not sourced from a real delivery platform.
