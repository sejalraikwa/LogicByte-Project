# LogicByte-Project

# FreshCart Orders Analysis

End-to-end analysis of an online grocery business's order data: cleaning, metric design, and insights, done three times in **Excel, SQL and Python** and cross-checked so all three produce identical results.

![Python]([https://img.shields.io/badge/Python-pandas%20%7C%20Matplotlib-blue](https://drive.google.com/file/d/12xgkCGMC0nMbmOVzR6WGNvEewdkvKwnI/view?usp=sharing))
![SQL]([https://img.shields.io/badge/SQL-SQLite%20%7C%20MySQL%208-orange](https://drive.google.com/file/d/1a1IJ9z94Vp-6KfO8PQrEzhNyTAsFiOMX/view?usp=sharing))
![Excel]([https://img.shields.io/badge/Excel-283%20live%20formulas-green](https://drive.google.com/file/d/1AhSnhUPZZc42QGf1IevXEaeXtpatqqWi/view?usp=sharing))

---

## Project Overview

FreshCart is an online grocery business. The raw order file contains **2,657 rows and 17 columns** covering orders from **1 Jan to 30 Dec 2025**. The goal was to clean the data, build a consistent set of business metrics, and answer three questions:

1. How did revenue and profit move over the year?
2. Which product categories actually make money?
3. Where are orders being cancelled?

> The full methodology, validation and findings are in the **[Process Report (PDF)](FreshCart_Process_Report_SejalRaikwar.pdf)**.

---

## Repository Contents

| File | Description |
|---|---|
| `p1_freshcart_orders_raw.csv` | Raw order data (2,657 rows, 17 columns) |
| `freshcart_orders_for_sql.csv` | Cleaned orders in the 12-column SQL schema |
| `FreshCart_Orders_Analysis.xlsx` | Excel workbook (6 sheets, 283 formulas, 0 errors) |
| `p1_schema.sql` | Schema for the `products` and `orders` tables |
| `freshcart_load_data.sql` | Loads 36 products and 2,577 orders |
| `freshcart_queries.sql` | Saved analysis queries (Q0 to Q6) |
| `p1_starter_completed.ipynb` | Python notebook (cleaning, analysis, charts, export) |
| `*.png` | Four charts, also embedded in the notebook |
| `FreshCart_Process_Report_SejalRaikwar.pdf` | Full process report |

---

## Data Cleaning

| Problem found | Rows affected | Action |
|---|---|---|
| Placeholder rows where every field is "0" | 57 | Removed |
| Orders with quantity 0 | 23 | Removed |
| Trailing spaces in city, category, payment mode | ~217 | Trimmed |
| City spelling variants (Bombay, Madras, Calcutta, etc.) | 85 | Standardised to Mumbai, Chennai, Kolkata |
| Payment-mode variants (CARD, GPay, Cash) | 593 | Standardised to Card, UPI, COD |
| Header typo (`delivered_revenue ` trailing space) | 1 column | Header trimmed |
| Dates stored as text | All rows | Converted to real dates (YYYY-MM-DD) |

**Result:** 2,577 clean orders, unique `order_id`s, no blank cells, 851 customers, 36 products.

**Judgement calls:** GPay merged into UPI and Cash into COD; zero-quantity orders removed rather than repaired (the true quantity can't be recovered); only *Delivered* orders count towards revenue and profit.

---

## Metric Definitions

All three tools use exactly the same definitions.

| Metric | Definition |
|---|---|
| Revenue | `quantity × unit_price × (1 − discount_pct / 100)`, Delivered orders only |
| Profit | `revenue − quantity × cost_price`, Delivered orders only |
| Profit margin | `profit / revenue` |
| Average order value | `revenue / number of delivered orders` |
| Cancellation rate | `cancelled orders / all orders` |
| Return rate | `returned orders / all orders` |

The revenue formula was verified against the `delivered_revenue` column in the raw file; both totals match exactly (₹809,220.15).

---

## Approach

### Excel
Six sheets: KPI Summary, Monthly Summary, Category Summary, City Cancellation Summary, Cleaned Data and Cleaning Log. Summaries use `COUNTIF`, `COUNTIFS` and `SUMIFS`, so every figure traces back to the data and updates if it changes.

### SQL
Queries calculate revenue and profit on the fly and join `orders` to `products` for cost price. Money is divided by `100.0` (not `100`) to avoid integer division, so results are identical in SQLite and MySQL 8.

| Query | Purpose |
|---|---|
| Q0 | Load check and KPI summary |
| Q1 | Orders by status |
| Q2 | Monthly revenue and profit |
| Q3 | Category summary |
| Q4 | City cancellation rate |
| Q5 | Top 10 products by revenue |
| Q6 | Payment mix |

### Python
The notebook follows seven steps: duplicates and blanks, date parsing (`parse_date()` handles three formats), standardisation with dictionary maps, calculations, validation, four charts with data-driven titles, and export.

---

## Validation: Excel vs SQL vs Python

| Check | Excel | SQL | Python |
|---|---|---|---|
| Clean orders | 2,577 | 2,577 | 2,577 |
| Delivered / Cancelled / Returned | 2,260 / 239 / 78 | 2,260 / 239 / 78 | 2,260 / 239 / 78 |
| Revenue (₹) | 809,220.15 | 809,220.15 | 809,220.15 |
| Profit (₹) | 103,087.15 | 103,087.15 | 103,087.15 |
| Cancellation rate | 9.3% | 9.3% | 9.3% |
| Unique customers | 851 | 851 | 851 |

---

## Key Findings

| Measure | Value |
|---|---|
| Delivered revenue | ₹809,220 |
| Delivered profit | ₹103,087 |
| Profit margin | 12.7% |
| Average order value | ₹358 |
| Delivered / Cancelled / Returned | 87.7% / 9.3% / 3.0% |

- **Revenue grew through the year** (about ₹44K in January to a peak of ₹90,820 in November), but **November had the lowest margin of the year (9.1%)** against about 14% in stronger months.
- **Staples bring in 41% of revenue but only 13% of profit** (3.9% margin). Fruits & Vegetables earn the most profit (₹20,818).
- **Kolkata cancels 21.1% of orders** (32 of 152), about 2.5x worse than the other six cities combined (8.5%).
- **Discounts erode profit:** margin falls from 20.7% at 0% discount to 0.5% at 20%, and turns negative at 25% and 30%. 295 delivered orders made a loss, costing ₹11,147.
- **COD has the highest cancellation rate** (11.0%) vs 8.8% for UPI and 8.9% for Card.
- **Dairy (12.5%) and Bakery (12.3%)** have the highest category cancellation rates, possibly due to short shelf life.

---

## Recommendations

1. **Investigate Kolkata:** review delivery times, stock availability and courier partner.
2. **Cap discounts at about 15%**, starting with Staples.
3. **Review Staples pricing:** a 3.9% margin leaves little room for cost increases.
4. **Encourage prepaid payment** with a small UPI or Card incentive to reduce COD cancellations.
5. **Review Dairy and Bakery fulfilment** for stock or freshness issues.
6. **Check which promotions ran in November**, the busiest month with the lowest margin.

---

## How to Run

**SQL**
```bash
# 1. Create the tables
sqlite3 freshcart.db < p1_schema.sql

# 2. Load 36 products and 2,577 orders
sqlite3 freshcart.db < freshcart_load_data.sql

# 3. Run the analysis queries
sqlite3 freshcart.db < freshcart_queries.sql
```
The queries use standard syntax and should also run on MySQL 8.

**Python**
```bash
pip install pandas numpy matplotlib jupyter
jupyter notebook p1_starter_completed.ipynb
```
Keep `p1_freshcart_orders_raw.csv` (and `p1_products.csv`, if you have it) beside the notebook. If the products file is missing, the notebook rebuilds the cost lookup from the raw file's `cost_price` column and prints a message saying so.

**Excel**
Open `FreshCart_Orders_Analysis.xlsx`. Every summary sheet is formula-driven from the *Cleaned Data* sheet.

---

## Assumptions and Limitations

- The products list was not supplied, so **cost prices were taken from the raw file's `cost_price` column**. SQL product IDs (P001 to P036) were created for loading and are not official IDs.
- Cancelled and returned orders carry no revenue in the source data, so revenue lost to them can only be estimated (the workbook uses each city's average delivered order value).
- GPay and Cash were merged into UPI and COD, which only affects the payment-mix view.
- The data covers **one year**, so seasonal conclusions are tentative.
- The Excel Cleaning Log shows 122 payment-mode changes because it was counted before zero-quantity rows were removed; the final dataset has 120 GPay and Cash rows.

---

## Skills Demonstrated

Data cleaning and validation · ETL thinking · SQL (joins, aggregations, schema design) · Python (pandas, Matplotlib) · Excel (SUMIFS, COUNTIFS, charts) · KPI design · Cross-tool reconciliation · Business insight and recommendations

---

## Author

**Sejal Raikwar**
B.Tech, Computer Science (Data Science)
[LinkedIn](https://www.linkedin.com/in/sejal-raikwar/) · sejalraikwar267@gmail.com
