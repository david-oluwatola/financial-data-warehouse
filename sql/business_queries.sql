-- 1. Failure percentage by payment method, merchant, and transaction type
SELECT
	pm.payment_method_name AS payment_method,
	COALESCE(m.merchant_name, 'Non-merchant transaction') AS merchant_name,
	tt.transaction_type_name,
	COUNT(*) AS total_transactions,
	SUM(CASE WHEN ts.transaction_status_name = 'Failed' THEN 1 ELSE 0 END) AS failed_transactions,
	ROUND(
		100.0 * SUM(CASE WHEN ts.transaction_status_name = 'Failed' THEN 1 ELSE 0 END)
		/ NULLIF(COUNT(*), 0),
		2
	) AS failed_transaction_percentage
FROM fact_transaction ft
JOIN dim_payment_method pm ON ft.payment_method_key = pm.payment_method_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
JOIN dim_transaction_type tt ON ft.transaction_type_key = tt.transaction_type_key
LEFT JOIN dim_merchant m ON ft.merchant_key = m.merchant_key
GROUP BY pm.payment_method_name, m.merchant_name, tt.transaction_type_name
ORDER BY failed_transaction_percentage DESC;

-- 2. Total processed volume and transaction count per merchant
SELECT
	m.merchant_name,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume,
	SUM(ft.transaction_fee) AS fee_revenue,
	SUM(ft.net_transaction_amount) AS processed_net_volume
FROM fact_transaction ft
JOIN dim_merchant m ON ft.merchant_key = m.merchant_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY m.merchant_name
ORDER BY processed_volume DESC;

-- 3. Highest-performing merchant by successful transactions
SELECT
	m.merchant_name,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume
FROM fact_transaction ft
JOIN dim_merchant m ON ft.merchant_key = m.merchant_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY m.merchant_name
ORDER BY successful_transactions DESC, processed_volume DESC
LIMIT 1;

-- 4. Most-used payment method by successful transaction count
SELECT
	pm.payment_method_name AS payment_method,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume
FROM fact_transaction ft
JOIN dim_payment_method pm ON ft.payment_method_key = pm.payment_method_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY pm.payment_method_name
ORDER BY successful_transactions DESC
LIMIT 1;

-- 5. Payment method generating the most fee profit
SELECT
	pm.payment_method_name AS payment_method,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume,
	SUM(ft.transaction_fee) AS fee_profit
FROM fact_transaction ft
JOIN dim_payment_method pm ON ft.payment_method_key = pm.payment_method_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY pm.payment_method_name
ORDER BY fee_profit DESC
LIMIT 1;

-- 6. Reversal rate by sender bank
SELECT
	b.bank_name,
	COUNT(*) AS total_transactions,
	SUM(CASE WHEN ft.is_reversal = TRUE THEN 1 ELSE 0 END) AS reversed_transactions,
	ROUND(
		100.0 * SUM(CASE WHEN ft.is_reversal = TRUE THEN 1 ELSE 0 END)
		/ NULLIF(COUNT(*), 0),
		2
	) AS reversal_rate_percentage
FROM fact_transaction ft
JOIN dim_bank b ON ft.sender_bank_key = b.bank_key
GROUP BY b.bank_name
ORDER BY reversal_rate_percentage DESC;

-- 7. Reversal rate by payment method
SELECT
	pm.payment_method_name AS payment_method,
	COUNT(*) AS total_transactions,
	SUM(CASE WHEN ft.is_reversal = TRUE THEN 1 ELSE 0 END) AS reversed_transactions,
	ROUND(
		100.0 * SUM(CASE WHEN ft.is_reversal = TRUE THEN 1 ELSE 0 END)
		/ NULLIF(COUNT(*), 0),
		2
	) AS reversal_rate_percentage
FROM fact_transaction ft
JOIN dim_payment_method pm ON ft.payment_method_key = pm.payment_method_key
GROUP BY pm.payment_method_name
ORDER BY reversal_rate_percentage DESC;

-- 8. Reversal rate by merchant
SELECT
	COALESCE(m.merchant_name, 'Non-merchant transaction') AS merchant_name,
	COUNT(*) AS total_transactions,
	SUM(CASE WHEN ft.is_reversal = TRUE THEN 1 ELSE 0 END) AS reversed_transactions,
	ROUND(
		100.0 * SUM(CASE WHEN ft.is_reversal = TRUE THEN 1 ELSE 0 END)
		/ NULLIF(COUNT(*), 0),
		2
	) AS reversal_rate_percentage
FROM fact_transaction ft
LEFT JOIN dim_merchant m ON ft.merchant_key = m.merchant_key
GROUP BY m.merchant_name
ORDER BY reversal_rate_percentage DESC;

-- 9. Overall transaction status distribution
SELECT
	ts.transaction_status_name,
	COUNT(*) AS transaction_count,
	ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS status_percentage,
	SUM(ft.transaction_amount) AS transaction_volume
FROM fact_transaction ft
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
GROUP BY ts.transaction_status_name
ORDER BY transaction_count DESC;

-- 10. Monthly processed volume and fee profit
SELECT
	d.year,
	d.month,
	d.month_name,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume,
	SUM(ft.transaction_fee) AS fee_profit
FROM fact_transaction ft
JOIN dim_date d ON ft.date_key = d.date_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

-- 11. Performance by transaction type
SELECT
	tt.transaction_type_name,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume,
	AVG(ft.transaction_amount) AS average_transaction_amount,
	SUM(ft.transaction_fee) AS fee_profit
FROM fact_transaction ft
JOIN dim_transaction_type tt ON ft.transaction_type_key = tt.transaction_type_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY tt.transaction_type_name
ORDER BY processed_volume DESC;

-- 12. Bank-to-bank processed volume
SELECT
	sender.bank_name AS sender_bank,
	receiver.bank_name AS receiver_bank,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume
FROM fact_transaction ft
JOIN dim_bank sender ON ft.sender_bank_key = sender.bank_key
JOIN dim_bank receiver ON ft.receiver_bank_key = receiver.bank_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY sender.bank_name, receiver.bank_name
ORDER BY processed_volume DESC;

-- 13. Customers with the highest processed volume
SELECT
	c.customer_name,
	COUNT(*) AS successful_transactions,
	SUM(ft.transaction_amount) AS processed_volume,
	SUM(ft.transaction_fee) AS fee_contribution
FROM fact_transaction ft
JOIN dim_customer c ON ft.customer_key = c.customer_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
WHERE ts.transaction_status_name = 'Completed'
GROUP BY c.customer_name
ORDER BY processed_volume DESC
LIMIT 10;

-- 14. Average transaction value by payment method and status
SELECT
	pm.payment_method_name AS payment_method,
	ts.transaction_status_name,
	COUNT(*) AS transaction_count,
	AVG(ft.transaction_amount) AS average_transaction_amount,
	SUM(ft.transaction_amount) AS total_volume
FROM fact_transaction ft
JOIN dim_payment_method pm ON ft.payment_method_key = pm.payment_method_key
JOIN dim_transaction_status ts ON ft.transaction_status_key = ts.transaction_status_key
GROUP BY pm.payment_method_name, ts.transaction_status_name
ORDER BY pm.payment_method_name, total_volume DESC;
