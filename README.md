# Banking Data SQL Analysis

## Overview
Advanced SQL analysis of a synthetic banking dataset containing 1.26M+ records 
across 7 tables — transactions, loans, accounts, customers, cards, branches, 
and merchants. The project demonstrates core SQL techniques used in financial 
data analyst roles.

## Key Findings
- High Value customers (avg balance ≥ $50,000) account for the largest share 
  of total deposits despite being the smallest customer segment
- Very High interest rate loans (> 15%) have the highest average loan amount — 
  indicating larger loans attract higher risk pricing
- Top 10 customers by transaction volume each spent over $580,000 — 
  significantly above the average customer spend
- Month-over-month transaction analysis reveals consistent growth trends 
  with seasonal fluctuations across the dataset period
- Card type usage shows clear spending pattern differences — 
  enabling targeted product strategy recommendations

## SQL Techniques Demonstrated
| Technique | Queries |
|---|---|
| Window Functions | RANK(), LAG(), SUM() OVER, running totals |
| CTEs | Single CTE, chained CTEs, CTE + window function |
| Aggregations | GROUP BY, CASE WHEN, HAVING, ROUND |
| Joins | INNER JOIN across 4 tables |
| Date Functions | STRFTIME, date extraction |
| String Functions | UPPER, TRIM, concatenation |

## Dataset
Synthetic Banking Dataset — Kaggle  
7 tables · 1.26M+ records · Covers transactions, loans, accounts, 
customers, cards, branches, merchants

## Files
- `banking_analysis.sql` — 10 annotated SQL queries

## How to Run
1. Download the dataset from Kaggle: Synthetic Banking Dataset
2. Open DB Browser for SQLite
3. Load `bank_sqlite.db`
4. Open `banking_analysis.sql` in the Execute SQL tab
5. Run each query individually (F5)

## Tools Used
- SQL (SQLite)
- DB Browser for SQLite
