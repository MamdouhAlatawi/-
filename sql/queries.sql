USE BankAnalytics;

-- 1) ملخص عام للعمليات المكتملة
SELECT COUNT(*) AS عدد_العمليات, SUM(amount) AS إجمالي_المبالغ,
       ROUND(AVG(amount), 2) AS متوسط_العملية, SUM(fee_amount) AS إجمالي_الرسوم
FROM Transactions
WHERE transaction_status = 'مكتملة';

-- 2) أداء الفروع
SELECT b.branch_name, b.city, COUNT(*) AS عدد_العمليات,
       SUM(t.amount) AS إجمالي_المبالغ, SUM(t.fee_amount) AS إجمالي_الرسوم
FROM Transactions t
JOIN bank_branches b ON b.branch_id = t.branch_id
WHERE t.transaction_status = 'مكتملة'
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY إجمالي_المبالغ DESC;

-- 3) الاتجاه الشهري
SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS الشهر,
       COUNT(*) AS عدد_العمليات, SUM(amount) AS إجمالي_المبالغ
FROM Transactions
WHERE transaction_status = 'مكتملة'
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY الشهر;

-- 4) استخدام القنوات
SELECT channel, COUNT(*) AS عدد_العمليات,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS النسبة
FROM Transactions
GROUP BY channel
ORDER BY عدد_العمليات DESC;

-- 5) نسبة حالات العمليات حسب مستوى المخاطر
SELECT a.risk_tier, COUNT(*) AS الإجمالي,
       SUM(CASE WHEN t.transaction_status = 'مرفوضة' THEN 1 ELSE 0 END) AS مرفوضة,
       SUM(CASE WHEN t.transaction_status = 'معلقة' THEN 1 ELSE 0 END) AS معلقة,
       ROUND(SUM(CASE WHEN t.transaction_status = 'مرفوضة' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS نسبة_الرفض
FROM Transactions t
JOIN Accounts a ON a.account_id = t.account_id
GROUP BY a.risk_tier
ORDER BY نسبة_الرفض DESC;

-- 6) شرائح العملاء
SELECT a.customer_segment, COUNT(*) AS عدد_العمليات,
       SUM(t.amount) AS إجمالي_المبالغ, ROUND(AVG(t.amount), 2) AS المتوسط
FROM Transactions t
JOIN Accounts a ON a.account_id = t.account_id
WHERE t.transaction_status = 'مكتملة'
GROUP BY a.customer_segment
ORDER BY إجمالي_المبالغ DESC;

-- 7) أعلى 3 عمليات مكتملة في كل فرع
WITH ranked AS (
    SELECT b.branch_name, t.transaction_id, t.amount,
           ROW_NUMBER() OVER (PARTITION BY b.branch_id ORDER BY t.amount DESC, t.transaction_id) AS الترتيب
    FROM Transactions t
    JOIN bank_branches b ON b.branch_id = t.branch_id
    WHERE t.transaction_status = 'مكتملة'
)
SELECT * FROM ranked WHERE الترتيب <= 3
ORDER BY branch_name, الترتيب;
