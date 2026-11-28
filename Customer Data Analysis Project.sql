SHOW DATABASES;
USE project_customer_segmentation;

SHOW TABLES;

-- Examine the structure and data types of the customer table
DESCRIBE customer;

-- Verify the column names and data types of the customer table
DESCRIBE project_customer_segmentation.customer;

-- Preview the first 10 records from the Customer Data Analysis dataset
SELECT *
FROM project_customer_segmentation.customer
LIMIT 10;

-- Count the total number of transaction records in the customer dataset
SELECT COUNT(*) AS total_transactions
FROM project_customer_segmentation.customer;

-- Check NULL values across all columns in the customer dataset
SELECT
    SUM(invoice_no IS NULL) AS missing_invoice_no,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(gender IS NULL) AS missing_gender,
    SUM(age IS NULL) AS missing_age,
    SUM(category IS NULL) AS missing_category,
    SUM(quantity IS NULL) AS missing_quantity,
    SUM(price IS NULL) AS missing_price,
    SUM(payment_method IS NULL) AS missing_payment_method,
    SUM(invoice_date IS NULL) AS missing_invoice_date,
    SUM(shopping_mall IS NULL) AS missing_shopping_mall
FROM project_customer_segmentation.customer;

-- Check for duplicate invoice numbers in the customer dataset
SELECT
    invoice_no,
    COUNT(*) AS occurrence_count
FROM project_customer_segmentation.customer
GROUP BY invoice_no
HAVING COUNT(*) > 1;

-- Check blank or whitespace-only values in all text columns
SELECT
    SUM(TRIM(invoice_no) = '') AS blank_invoice_no,
    SUM(TRIM(customer_id) = '') AS blank_customer_id,
    SUM(TRIM(gender) = '') AS blank_gender,
    SUM(TRIM(category) = '') AS blank_category,
    SUM(TRIM(payment_method) = '') AS blank_payment_method,
    SUM(TRIM(invoice_date) = '') AS blank_invoice_date,
    SUM(TRIM(shopping_mall) = '') AS blank_shopping_mall
FROM project_customer_segmentation.customer;

-- Validate age, quantity, and price values in the customer dataset
SELECT
    MIN(age) AS minimum_age,
    MAX(age) AS maximum_age,
    SUM(age <= 0 OR age > 120) AS invalid_age_count,
    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity,
    SUM(quantity <= 0) AS invalid_quantity_count,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    SUM(price <= 0) AS invalid_price_count
FROM project_customer_segmentation.customer;

-- Verify the transaction date range and identify unparseable dates
SELECT
    MIN(STR_TO_DATE(invoice_date, '%d-%m-%Y')) AS earliest_date,
    MAX(STR_TO_DATE(invoice_date, '%d-%m-%Y')) AS latest_date,
    SUM(STR_TO_DATE(invoice_date, '%d-%m-%Y') IS NULL) AS invalid_date_count
FROM project_customer_segmentation.customer;


-- Analyze shopping transaction distribution by gender
SELECT
    gender,
    COUNT(*) AS total_transactions,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*)
        FROM project_customer_segmentation.customer),
        2
    ) AS transaction_percentage
FROM project_customer_segmentation.customer
GROUP BY gender
ORDER BY total_transactions DESC;


-- Calculate the total number of products purchased by each gender
SELECT
    gender,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_products_purchased,
    ROUND(AVG(quantity), 2) AS avg_products_per_transaction
FROM project_customer_segmentation.customer
GROUP BY gender
ORDER BY total_products_purchased DESC;


-- Calculate total revenue, average transaction value, and revenue share by gender
SELECT
    gender,
    COUNT(*) AS total_transactions,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value,
    ROUND(
        SUM(quantity * price) * 100.0 /
        (SELECT SUM(quantity * price)
         FROM project_customer_segmentation.customer),
        2
    ) AS revenue_percentage
FROM project_customer_segmentation.customer
GROUP BY gender
ORDER BY total_revenue DESC;


-- Analyze transactions, products purchased, and revenue across customer age groups
SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age BETWEEN 56 AND 69 THEN '56-69'
        ELSE 'Other'
    END AS age_group,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_products_purchased,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY age_group
ORDER BY MIN(age);


-- Analyze transaction volume, products sold, and revenue by product category
SELECT
    category,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value,
    ROUND(
        SUM(quantity * price) * 100.0 /
        (SELECT SUM(quantity * price)
         FROM project_customer_segmentation.customer),
        2
    ) AS revenue_percentage
FROM project_customer_segmentation.customer
GROUP BY category
ORDER BY total_revenue DESC;

-- Analyze transaction count, total revenue, and revenue contribution by payment method
SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM project_customer_segmentation.customer),
        2
    ) AS transaction_percentage
FROM project_customer_segmentation.customer
GROUP BY payment_method
ORDER BY total_transactions DESC;


-- Analyze total transactions, products sold, revenue, and average transaction value by shopping mall
SELECT
    shopping_mall,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value,
    ROUND(
        SUM(quantity * price) * 100.0 /
        (SELECT SUM(quantity * price)
         FROM project_customer_segmentation.customer),
        2
    ) AS revenue_percentage
FROM project_customer_segmentation.customer
GROUP BY shopping_mall
ORDER BY total_revenue DESC;


-- Analyze monthly transaction volume, products sold, and total revenue over time
SELECT
    DATE_FORMAT(
        STR_TO_DATE(invoice_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS sales_month,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY sales_month
ORDER BY sales_month ASC;


-- Analyze yearly sales performance, transaction volume, and total revenue
SELECT
    YEAR(STR_TO_DATE(invoice_date, '%d-%m-%Y')) AS sales_year,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY sales_year
ORDER BY sales_year ASC;


-- Analyze quarterly sales performance to identify high-performing quarters
SELECT
    YEAR(STR_TO_DATE(invoice_date, '%d-%m-%Y')) AS sales_year,
    QUARTER(STR_TO_DATE(invoice_date, '%d-%m-%Y')) AS sales_quarter,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY sales_year, sales_quarter
ORDER BY sales_year ASC, sales_quarter ASC;


-- Analyze customer purchase frequency and identify repeat customers
SELECT
    customer_id,
    COUNT(DISTINCT invoice_no) AS total_purchases,
    SUM(quantity) AS total_products_purchased,
    ROUND(SUM(quantity * price), 2) AS total_spending
FROM project_customer_segmentation.customer
GROUP BY customer_id
ORDER BY total_purchases DESC, total_spending DESC
LIMIT 20;


-- Verify unique customers and count one-time versus repeat customers
SELECT
    COUNT(*) AS total_unique_customers,
    SUM(total_purchases = 1) AS one_time_customers,
    SUM(total_purchases > 1) AS repeat_customers,
    MAX(total_purchases) AS maximum_purchases_per_customer
FROM (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice_no) AS total_purchases
    FROM project_customer_segmentation.customer
    GROUP BY customer_id
) AS customer_purchase_summary;

-- Validate the total revenue and transaction count from the original customer dataset
SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(quantity * price), 2) AS total_revenue
FROM project_customer_segmentation.customer;
          
-- Independently validate spending segments using the verified spending boundaries
-- Segmentation method: Fixed customer spending thresholds.
-- Low: <= 293.25 TRY; Medium: > 293.25 to <= 1200.32 TRY.
-- High: > 1200.32 TRY. These thresholds are dataset-specific.
SELECT
    CASE
        WHEN total_spending <= 293.25 THEN 'Low Spending'
        WHEN total_spending <= 1200.32 THEN 'Medium Spending'
        ELSE 'High Spending'
    END AS spending_group,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_spending), 2) AS total_revenue,
    ROUND(AVG(total_spending), 2) AS avg_customer_spending
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    GROUP BY customer_id
) AS customer_spending
GROUP BY spending_group
ORDER BY FIELD(
    spending_group,
    'Low Spending',
    'Medium Spending',
    'High Spending'
);


-- Count customers with spending equal to the two segment boundary values
SELECT
    total_spending,
    COUNT(*) AS customers_at_boundary
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    GROUP BY customer_id
) AS customer_spending
WHERE total_spending IN (293.25, 1200.32)
GROUP BY total_spending
ORDER BY total_spending;


-- Identify the most frequently repeated customer spending amounts
SELECT
    total_spending,
    COUNT(*) AS total_customers
FROM (
    SELECT
        customer_id,
        ROUND(SUM(quantity * price), 2) AS total_spending
    FROM project_customer_segmentation.customer
    GROUP BY customer_id
) AS customer_spending
GROUP BY total_spending
ORDER BY total_customers DESC, total_spending ASC
LIMIT 10;

-- Calculate revenue contribution percentage for each customer spending segment
SELECT
    CASE
        WHEN total_spending <= 293.25
            THEN 'Low Spending'
        WHEN total_spending <= 1200.32
            THEN 'Medium Spending'
        ELSE 'High Spending'
    END AS spending_group,

    COUNT(*) AS total_customers,

    ROUND(SUM(total_spending), 2) AS total_revenue,

    ROUND(
        SUM(total_spending) * 100.0 /
        (SELECT SUM(quantity * price)
         FROM project_customer_segmentation.customer),
        2
    ) AS revenue_percentage

FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_spending

GROUP BY spending_group

ORDER BY FIELD(
    spending_group,
    'Low Spending',
    'Medium Spending',
    'High Spending'
);

-- Measure the revenue contribution of the top 10% highest-spending customers
-- Top 10% customers: CEIL(99457 * 0.10) = 9946.
-- Customers are ranked by total spending in descending order.
SELECT
    COUNT(*) AS top_10_percent_customers,
    ROUND(SUM(total_spending), 2) AS top_10_percent_revenue,
    ROUND(
        SUM(total_spending) * 100.0 /
        (SELECT SUM(quantity * price)
         FROM project_customer_segmentation.customer),
        2
    ) AS revenue_contribution_percentage
FROM (
    SELECT customer_id, total_spending
    FROM (
        SELECT
            customer_id,
            SUM(quantity * price) AS total_spending
        FROM project_customer_segmentation.customer
        WHERE customer_id IS NOT NULL
        GROUP BY customer_id
    ) AS customer_totals
    ORDER BY total_spending DESC, customer_id ASC
    LIMIT 9946
) AS top_customers;

-- Calculate the revenue share generated by the top 20% highest-spending customers
-- Top 20% customers: CEIL(99457 * 0.20) = 19892.
-- Customers are ranked by total spending in descending order.
SELECT
    COUNT(*) AS top_20_percent_customers,
    ROUND(SUM(total_spending), 2) AS top_20_percent_revenue,
    ROUND(
        SUM(total_spending) * 100.0 /
        (SELECT SUM(quantity * price)
         FROM project_customer_segmentation.customer),
        2
    ) AS revenue_contribution_percentage
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
    ORDER BY total_spending DESC, customer_id ASC
    LIMIT 19892
) AS top_customers;
    
    -- Validate transaction count, unique customers, revenue, and missing customer IDs
SELECT
    COUNT(*) AS total_transaction_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)
        AS missing_customer_ids,
    ROUND(SUM(quantity * price), 2) AS total_revenue
FROM project_customer_segmentation.customer;

-- Check missing and invalid values affecting transaction and revenue accuracy
SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN invoice_no IS NULL
        THEN 1 ELSE 0 END) AS missing_invoice_no,

    SUM(CASE WHEN quantity IS NULL
        THEN 1 ELSE 0 END) AS missing_quantity,

    SUM(CASE WHEN price IS NULL
        THEN 1 ELSE 0 END) AS missing_price,

    SUM(CASE WHEN quantity <= 0
        THEN 1 ELSE 0 END) AS invalid_quantity,

    SUM(CASE WHEN price <= 0
        THEN 1 ELSE 0 END) AS invalid_price,

    SUM(CASE WHEN quantity IS NULL OR price IS NULL
        THEN 1 ELSE 0 END) AS rows_with_missing_revenue_inputs

FROM project_customer_segmentation.customer;

-- Check invoice uniqueness and identify repeated invoice numbers
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT invoice_no) AS unique_invoices,
    COUNT(*) - COUNT(DISTINCT invoice_no)
        AS additional_rows_with_repeated_invoice_no,
    ROUND(
        COUNT(DISTINCT invoice_no) * 100.0 / COUNT(*),
        2
    ) AS invoice_uniqueness_percentage
FROM project_customer_segmentation.customer;

-- Analyze average spending and spending variability across unique customers
SELECT
    COUNT(*) AS total_customers,
    ROUND(AVG(total_spending), 2) AS mean_spending,
    ROUND(STDDEV_SAMP(total_spending), 2) AS spending_std_dev,
    ROUND(MIN(total_spending), 2) AS minimum_spending,
    ROUND(MAX(total_spending), 2) AS maximum_spending
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_spending;

-- Find the median customer spending using the middle ranked customer
SELECT
    ROUND(total_spending, 2) AS median_customer_spending
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_spending
ORDER BY total_spending ASC, customer_id ASC
LIMIT 1 OFFSET 49728;

-- Calculate the coefficient of variation to measure relative customer spending variability
SELECT
    COUNT(*) AS total_customers,
    ROUND(AVG(total_spending), 2) AS mean_spending,
    ROUND(STDDEV_SAMP(total_spending), 2) AS spending_std_dev,
    ROUND(
        STDDEV_SAMP(total_spending) /
NULLIF(AVG(total_spending), 0) * 100,
        2
    ) AS coefficient_of_variation_pct
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_spending;

-- Calculate Q1 and Q3 using the ordered spending distribution
SELECT
    ROUND(MIN(total_spending), 2) AS q1_spending,
    ROUND(MAX(total_spending), 2) AS q3_spending,
    ROUND(MAX(total_spending) - MIN(total_spending), 2) AS iqr
FROM (
    SELECT total_spending
    FROM (
        SELECT
            customer_id,
            SUM(quantity * price) AS total_spending
        FROM project_customer_segmentation.customer
        WHERE customer_id IS NOT NULL
        GROUP BY customer_id
    ) AS customer_totals
    ORDER BY total_spending ASC, customer_id ASC
    LIMIT 49729 OFFSET 24864
) AS middle_spending;

-- Identify high-spending outliers and calculate their revenue contribution
-- Outlier method: Q3 + 1.5 * IQR.
-- Q3 = 2700.72 TRY; IQR = 2564.37 TRY.
-- Upper outlier threshold = 6547.275 TRY.
-- High spending does not automatically indicate a data error.
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE
        WHEN total_spending > 6547.275 THEN 1
        ELSE 0
    END) AS high_spending_outliers,
    ROUND(
        SUM(CASE
            WHEN total_spending > 6547.275 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS outlier_customer_percentage,
    ROUND(
        SUM(CASE
            WHEN total_spending > 6547.275
            THEN total_spending
            ELSE 0
        END),
        2
    ) AS outlier_total_revenue,
    ROUND(
        SUM(CASE
            WHEN total_spending > 6547.275
            THEN total_spending
            ELSE 0
        END) * 100.0 / NULLIF(SUM(total_spending), 0),
        2
    ) AS outlier_revenue_percentage
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_spending;

-- Compare customer counts, average spending, and revenue across outlier groups
SELECT
    CASE
        WHEN total_spending > 6547.275
            THEN 'High-Spending Outliers'
        ELSE 'Regular Customers'
    END AS customer_group,
    COUNT(*) AS total_customers,
    ROUND(AVG(total_spending), 2) AS avg_spending,
    ROUND(MIN(total_spending), 2) AS min_spending,
    ROUND(MAX(total_spending), 2) AS max_spending,
    ROUND(SUM(total_spending), 2) AS total_revenue
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_spending
GROUP BY customer_group
ORDER BY avg_spending DESC;

-- Analyze customer distribution and revenue contribution by spending range
SELECT
    spending_range,
    COUNT(*) AS total_customers,
    ROUND(COUNT(*) * 100.0 /
    (SELECT COUNT(DISTINCT customer_id)
     FROM project_customer_segmentation.customer
     WHERE customer_id IS NOT NULL), 2)
        AS customer_percentage,
    ROUND(AVG(total_spending), 2)
        AS avg_spending,
    ROUND(SUM(total_spending), 2)
        AS total_revenue,
    ROUND(SUM(total_spending) * 100.0 /
    (SELECT SUM(quantity * price)
     FROM project_customer_segmentation.customer
     WHERE customer_id IS NOT NULL), 2)
        AS revenue_percentage
FROM (
    SELECT
        customer_id,
        SUM(quantity * price) AS total_spending,
        CASE
            WHEN SUM(quantity * price) < 500
                THEN 'Below 500'
            WHEN SUM(quantity * price) < 2000
                THEN '500 - 1999'
            WHEN SUM(quantity * price) < 5000
                THEN '2000 - 4999'
            WHEN SUM(quantity * price) < 10000
                THEN '5000 - 9999'
            ELSE '10000 and Above'
        END AS spending_range
    FROM project_customer_segmentation.customer
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
) AS customer_spending
GROUP BY spending_range
ORDER BY MIN(total_spending);

-- Step 48: Analyze product category performance by gender
SELECT
    gender,
    category,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY gender, category
ORDER BY category ASC, total_revenue DESC;

-- Step 49: Analyze product category revenue by customer age group
SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age BETWEEN 56 AND 69 THEN '56-69'
ELSE 'Other'
    END AS age_group,
    category,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY age_group, category
ORDER BY age_group, total_revenue DESC;

-- Step 50: Analyze transaction volume and revenue by payment method
SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM project_customer_segmentation.customer), 2)
        AS transaction_percentage,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY payment_method
ORDER BY total_revenue DESC;

-- Step 51: Analyze revenue and transaction performance by shopping mall
SELECT
    shopping_mall,
    COUNT(*) AS total_transactions,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM project_customer_segmentation.customer), 2)
        AS transaction_percentage,
    SUM(quantity) AS products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY shopping_mall
ORDER BY total_revenue DESC;

-- Step 52: Analyze product category performance across shopping malls
SELECT
    shopping_mall,
    category,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS products_sold,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(AVG(quantity * price), 2) AS avg_transaction_value
FROM project_customer_segmentation.customer
GROUP BY shopping_mall, category
ORDER BY shopping_mall ASC, total_revenue DESC;

-- Export source data for Power BI analysis
SELECT *
FROM project_customer_segmentation.customer;































