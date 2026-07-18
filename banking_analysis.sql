-- ============================================
-- Banking Data SQL Analysis
-- Shreya Sikhwal
-- Dataset: Synthetic Banking Dataset (Kaggle)
-- ============================================

-- Q1: Total balance and average balance by account type
SELECT account_type,
       COUNT(*) AS total_accounts,
       ROUND(SUM(balance_usd), 2) AS total_balance,
       ROUND(AVG(balance_usd), 2) AS avg_balance
FROM accounts
GROUP BY account_type
ORDER BY avg_balance DESC;

-- Q2: Loan distribution by interest rate tier
SELECT 
    CASE 
        WHEN interest_rate < 5 THEN 'Low (< 5%)'
        WHEN interest_rate BETWEEN 5 AND 10 THEN 'Medium (5-10%)'
        WHEN interest_rate BETWEEN 10 AND 15 THEN 'High (10-15%)'
        ELSE 'Very High (> 15%)'
    END AS rate_tier,
    COUNT(*) AS total_loans,
    ROUND(AVG(loan_amount), 2) AS avg_loan_amount,
    ROUND(SUM(loan_amount), 2) AS total_loan_amount
FROM loans
GROUP BY rate_tier
ORDER BY total_loans DESC;

-- Q3: Top 10 customers by total transaction volume (RANK)
SELECT customer_id,
       total_spent,
       RANK() OVER (ORDER BY total_spent DESC) AS spending_rank
FROM (
    SELECT a.customer_id,
           ROUND(SUM(t.amount_usd), 2) AS total_spent
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    GROUP BY a.customer_id
) ranked
LIMIT 10;

-- Q4: Month-over-month transaction volume (LAG)
SELECT txn_month,
       monthly_total,
       LAG(monthly_total) OVER (ORDER BY txn_month) AS prev_month_total,
       ROUND(monthly_total - LAG(monthly_total) 
             OVER (ORDER BY txn_month), 2) AS mom_change
FROM (
    SELECT STRFTIME('%Y-%m', transaction_date) AS txn_month,
           ROUND(SUM(amount_usd), 2) AS monthly_total
    FROM transactions
    GROUP BY txn_month
) monthly
ORDER BY txn_month;

-- Q5: Running total of transactions over time (SUM OVER)
SELECT txn_month,
       monthly_total,
       ROUND(SUM(monthly_total) OVER (ORDER BY txn_month), 2) AS running_total
FROM (
    SELECT STRFTIME('%Y-%m', transaction_date) AS txn_month,
           ROUND(SUM(amount_usd), 2) AS monthly_total
    FROM transactions
    GROUP BY txn_month
) monthly
ORDER BY txn_month;

-- Q6: High-value customers above average spending (CTE)
WITH customer_summary AS (
    SELECT c.customer_id,
           c.first_name || ' ' || c.last_name AS full_name,
           c.city,
           COUNT(t.transaction_id) AS total_transactions,
           ROUND(SUM(t.amount_usd), 2) AS total_spent
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN transactions t ON a.account_id = t.account_id
    GROUP BY c.customer_id
)
SELECT *
FROM customer_summary
WHERE total_spent > (SELECT AVG(total_spent) FROM customer_summary)
ORDER BY total_spent DESC
LIMIT 20;

-- Q7: Loan summary by interest rate with ranking (CTE + Window Function)
WITH loan_summary AS (
    SELECT 
        CASE 
            WHEN interest_rate < 5 THEN 'Low'
            WHEN interest_rate BETWEEN 5 AND 10 THEN 'Medium'
            WHEN interest_rate BETWEEN 10 AND 15 THEN 'High'
            ELSE 'Very High'
        END AS rate_tier,
        COUNT(*) AS total_loans,
        ROUND(SUM(loan_amount), 2) AS total_amount,
        ROUND(AVG(loan_amount), 2) AS avg_amount
    FROM loans
    GROUP BY rate_tier
)
SELECT *,
       RANK() OVER (ORDER BY total_amount DESC) AS tier_rank
FROM loan_summary
ORDER BY tier_rank;

-- Q8: Customer risk segmentation (Chained CTEs)
WITH account_balances AS (
    SELECT customer_id,
           ROUND(AVG(balance_usd), 2) AS avg_balance,
           COUNT(*) AS num_accounts
    FROM accounts
    GROUP BY customer_id
),
risk_segments AS (
    SELECT customer_id,
           avg_balance,
           num_accounts,
           CASE
               WHEN avg_balance >= 50000 THEN 'High Value'
               WHEN avg_balance BETWEEN 10000 AND 49999 THEN 'Medium Value'
               WHEN avg_balance BETWEEN 1000 AND 9999 THEN 'Low Value'
               ELSE 'At Risk'
           END AS risk_segment
    FROM account_balances
)
SELECT risk_segment,
       COUNT(*) AS customer_count,
       ROUND(AVG(avg_balance), 2) AS avg_balance,
       ROUND(SUM(avg_balance), 2) AS total_balance
FROM risk_segments
GROUP BY risk_segment
ORDER BY avg_balance DESC;

-- Q9: Transaction trends by merchant city (Date + String Functions)
SELECT UPPER(TRIM(m.city)) AS merchant_city,
       STRFTIME('%Y', t.transaction_date) AS txn_year,
       COUNT(*) AS total_transactions,
       ROUND(SUM(t.amount_usd), 2) AS total_amount
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY merchant_city, txn_year
ORDER BY total_amount DESC
LIMIT 20;

-- Q10: Card type usage analysis (String Functions + Joins)
SELECT UPPER(c.card_type) AS card_type,
       COUNT(DISTINCT c.card_id) AS total_cards,
       COUNT(t.transaction_id) AS total_transactions,
       ROUND(AVG(a.balance_usd), 2) AS avg_account_balance,
       ROUND(SUM(t.amount_usd), 2) AS total_spent
FROM cards c
JOIN accounts a ON c.account_id = a.account_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY card_type
ORDER BY total_spent DESC;