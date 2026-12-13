-- =====================================================
-- Q1: VIEW ALL DATA
-- Purpose: Display all columns and rows
-- =====================================================
SELECT * FROM amazon_data.dbo.amazon;

-- =====================================================
-- Q2: DISPLAY SELECTED COLUMNS WITH ROUNDED PRICES
-- Purpose: Display product details and rounded prices
-- =====================================================
SELECT 
    product_name,
    category,
    CAST(ROUND(actual_price,0) AS INT) AS actual_price,
    CAST(ROUND(discounted_price,0) AS INT) AS discount_price,
    discount_percentage
FROM amazon_data.dbo.amazon;

-- =====================================================
-- Q3: PRODUCTS WITH DISCOUNT ABOVE 50%
-- Purpose: Filter highly discounted products
-- =====================================================
SELECT * FROM amazon_data.dbo.amazon
WHERE discount_percentage>50;

-- =====================================================
-- Q4: DISPLAY PRODUCT DETAILS
-- Purpose: Display selected product information
-- =====================================================
SELECT
    product_name,
    category,
    actual_price,
    CAST(ROUND(discounted_price, 0) AS INT) AS discount_price,
    discount_percentage
FROM amazon_data.dbo.amazon;

-- =====================================================
-- Q5: TOP 10 PRODUCTS BY DISCOUNTED PRICE
-- Purpose: Find products with highest discounted prices
-- =====================================================
SELECT TOP 10
    product_name,
    category,
    CAST(ROUND(actual_price,0) AS INT) AS actual_price,
    CAST(ROUND(discounted_price,0) AS INT) AS discount_price
FROM amazon_data.dbo.amazon
ORDER BY TRY_CAST(discounted_price AS FLOAT) DESC;

-- =====================================================
-- Q6: PRODUCTS WITH RATING 4 OR ABOVE
-- Purpose: Find highly rated products
-- =====================================================
SELECT 
    product_name,
    category,
    ROUND(TRY_CAST(rating AS DECIMAL(3,2)),2) AS rating,
    CAST(ROUND(actual_price,0) AS INT) AS actual_price
FROM amazon_data.DBO.amazon
WHERE (TRY_CAST(rating AS DECIMAL(3,2))>=4.0)
ORDER BY TRY_CAST(rating AS DECIMAL(3,2)) DESC;

-- =====================================================
-- Q7: PRODUCT NAMES WITH RATING 4 OR ABOVE
-- Purpose: Display names and categories of highly rated products
-- =====================================================
SELECT 
    product_name,
    category
FROM amazon_data.DBO.amazon
WHERE (TRY_CAST(rating AS DECIMAL(3,2))>=4.0)
ORDER BY TRY_CAST(rating AS DECIMAL(3,2)) DESC;

-- =====================================================
-- Q8: AVERAGE RATING BY PRODUCT
-- Purpose: Calculate average rating for each product
-- =====================================================
SELECT
    product_name,
    category,
    AVG(TRY_CAST(rating AS FLOAT)) AS avg_rating
FROM amazon_data.dbo.amazon
GROUP BY product_name, category
ORDER BY avg_rating DESC;

-- =====================================================
-- Q9: COUNT PRODUCTS BY CATEGORY AND PRODUCT NAME
-- Purpose: Count occurrences of product names within categories
-- =====================================================
SELECT 
    product_name,
    category,
    COUNT(*) AS product_count
FROM amazon_data.dbo.amazon
GROUP BY category, product_name
ORDER BY product_count DESC;

-- =====================================================
-- Q10: PRODUCTS WITH DISCOUNT ABOVE OVERALL AVERAGE
-- Purpose: Compare each discount with overall average discount
-- =====================================================
SELECT 
    product_name,
    discount_percentage
FROM amazon_data.DBO.amazon
WHERE TRY_CAST(discount_percentage AS FLOAT) >
(
    SELECT AVG(TRY_CAST(discount_percentage AS FLOAT))
    FROM amazon_data.dbo.amazon
);

-- =====================================================
-- Q11: PRODUCTS WITH HIGHEST OVERALL RATING
-- Purpose: Find products having the maximum rating
-- =====================================================
SELECT 
    product_name,
    category,
    rating
FROM amazon_data.DBO.amazon
WHERE TRY_CAST(rating AS FLOAT) =
(
    SELECT MAX(TRY_CAST(rating AS FLOAT))
    FROM amazon_data.dbo.amazon
);

-- =====================================================
-- Q12: PRODUCTS PRICED ABOVE THEIR CATEGORY AVERAGE
-- Purpose: Compare each product price with its category average
-- =====================================================
SELECT 
    a.product_name,
    a.category,
    a.actual_price
FROM amazon_data.DBO.amazon AS a
WHERE TRY_CAST(a.actual_price AS FLOAT) >
(
SELECT AVG(TRY_CAST(b.actual_price AS FLOAT))
    FROM amazon_data.dbo.amazon AS b
    WHERE b.category = a.category
);

-- =====================================================
-- Q13: PRODUCTS WITH RATINGS THAT APPEAR MULTIPLE TIMES
-- Purpose: Find rating values shared by multiple records
-- =====================================================
SELECT 
    a.product_name,
    a.category,
    a.rating
FROM amazon_data.DBO.amazon AS a
WHERE TRY_CAST(a.rating AS FLOAT) IN
(
    SELECT TRY_CAST(b.rating AS FLOAT)    
    FROM amazon_data.DBO.amazon AS b
    GROUP BY TRY_CAST(b.rating AS FLOAT)
    HAVING count(*)>1
);

-- =====================================================
-- Q14: FIND DUPLICATE PRODUCT CATEGORY RATING COMBINATIONS
-- Purpose: Find repeated combinations in the dataset
-- =====================================================
SELECT 
    product_name,
    category,
    rating
FROM amazon_data.dbo.amazon
GROUP BY product_name,category,rating
HAVING COUNT(*)>1;

-- =====================================================
-- Q15: HIGHEST ACTUAL PRICE IN EACH CATEGORY
-- Purpose: Find most expensive product(s) per category
-- =====================================================
SELECT 
    a.product_name,
    a.category,
    a.actual_price
FROM amazon_data.dbo.amazon AS a
WHERE TRY_CAST(a.actual_price AS FLOAT) =
(
    SELECT MAX(TRY_CAST(b.actual_price AS FLOAT))
    FROM amazon_data.dbo.amazon AS b
    WHERE b.category = a.category
);

-- =====================================================
-- Q16: PRODUCTS RATED BELOW THEIR CATEGORY AVERAGE
-- Purpose: Identify products with below-average category ratings
-- =====================================================
SELECT 
    a.product_name,
    a.category,
    a.rating
FROM amazon_data.dbo.amazon AS a
WHERE TRY_CAST(a.rating AS FLOAT) <
(
    SELECT AVG(TRY_CAST(b.rating AS FLOAT))
    FROM amazon_data.dbo.amazon AS b
    WHERE b.category = a.category
);

-- =====================================================
-- Q17: CATEGORIES WITH ABOVE-AVERAGE PRODUCT COUNTS
-- Purpose: Find categories containing more products than average
-- =====================================================
WITH Total_count AS
(
    SELECT 
        category,
        COUNT(*) AS product_count
    FROM amazon_data.dbo.amazon
    GROUP BY category
)
SELECT 
    category,
    product_count
FROM Total_count
WHERE product_count >
(
    SELECT AVG(product_count)
    FROM Total_count
);

-- =====================================================
-- Q18: CLASSIFY PRODUCTS BASED ON RATING
-- Purpose: Categorize ratings using CASE
-- =====================================================
SELECT
    product_name,
    category,
    rating,
    CASE
        WHEN TRY_CAST(rating AS FLOAT) >= 4.5 THEN 'Excellent'
        WHEN TRY_CAST(rating AS FLOAT) >= 4.0 THEN 'Very Good'
        WHEN TRY_CAST(rating AS FLOAT) >= 3.0 THEN 'Good'
        WHEN TRY_CAST(rating AS FLOAT) >= 2.0 THEN 'Average'
        ELSE 'Low'
    END AS rating_label
FROM amazon_data.dbo.amazon;

-- =====================================================
-- Q19: RANK PRODUCTS BY RATING WITHIN EACH CATEGORY
-- Purpose: Rank products from highest to lowest rating
-- =====================================================
SELECT
    product_name,
    category,
    rating,
    RANK() OVER (
        PARTITION BY category
        ORDER BY TRY_CAST(rating AS FLOAT) DESC
    ) AS[Rank]
FROM amazon_data.dbo.amazon;

-- =====================================================
-- Q20: TOP 3 RATING RANKS WITHIN EACH CATEGORY
-- Purpose: Display top three ranks per category including ties
-- =====================================================
WITH product_ranking AS
(
    SELECT
        product_name,
        category,
        rating,
        RANK() OVER
        (
            PARTITION BY category
            ORDER BY TRY_CAST(rating AS FLOAT) DESC
        ) AS [Rank]
    FROM amazon_data.dbo.amazon
)
SELECT
    product_name,
    category,
    rating,
    [Rank]
FROM product_ranking
WHERE [Rank] <= 3
ORDER BY category, [Rank];

-- =====================================================
-- Q21: TOP 3 DISCOUNT RANKS WITHIN EACH CATEGORY
-- Purpose: Find products with highest discounts per category
-- =====================================================
WITH Product_ranking AS
(
    SELECT
        product_name,
        category,
        discount_percentage,
        RANK() OVER (
            PARTITION BY category
            ORDER BY TRY_CAST(discount_percentage AS FLOAT) DESC
        ) AS [Rank]
    FROM amazon_data.dbo.amazon
)
SELECT
    product_name,
    category,
    discount_percentage,
    [Rank]
FROM Product_ranking
WHERE [Rank] <= 3
ORDER BY category, [Rank];

-- =====================================================
-- Q22: RATING DIFFERENCE FROM CATEGORY AVERAGE
-- Purpose: Compare individual rating against category average
-- =====================================================
SELECT
    product_name,
    category,
    TRY_CAST(rating AS FLOAT) AS rating,
    AVG(TRY_CAST(rating AS FLOAT))
        OVER(PARTITION BY category) AS category_avg,
    TRY_CAST(rating AS FLOAT) -
    AVG(TRY_CAST(rating AS FLOAT))
        OVER(PARTITION BY category) AS rating_difference
FROM amazon_data.dbo.amazon;

-- =====================================================
-- Q23: CATEGORIES WITH ABOVE-OVERALL-AVERAGE RATINGS
-- Purpose: Compare category average rating with overall average
-- =====================================================
SELECT
    category,
    AVG(TRY_CAST(rating AS FLOAT)) AS category_avg,
    (SELECT AVG(TRY_CAST(rating AS FLOAT))
     FROM amazon_data.dbo.amazon) AS overall_avg
FROM amazon_data.dbo.amazon
GROUP BY category
HAVING AVG(TRY_CAST(rating AS FLOAT)) >
       (SELECT AVG(TRY_CAST(rating AS FLOAT))
        FROM amazon_data.dbo.amazon)
ORDER BY category_avg DESC;

-- =====================================================
-- Q24: ABOVE-AVERAGE RATING AND BELOW-AVERAGE DISCOUNT
-- Purpose: Find highly rated products with lower discounts
-- =====================================================
SELECT
    product_name,
    category,
    rating,
    discount_percentage
    FROM amazon_data.dbo.amazon
    WHERE TRY_CAST(rating AS float)>
   (SELECT AVG(TRY_CAST(rating AS FLOAT))
       FROM amazon_data.dbo.amazon)
AND TRY_CAST(discount_percentage AS FLOAT) <
      (SELECT AVG(TRY_CAST(discount_percentage AS FLOAT))
       FROM amazon_data.dbo.amazon)
ORDER BY TRY_CAST(rating AS FLOAT) DESC;

-- =====================================================
-- Q25: ABOVE-CATEGORY-AVERAGE RATING AND ABOVE-OVERALL-AVERAGE PRICE
-- Purpose: Find products meeting both rating and price conditions
-- =====================================================
WITH ProductMetrics AS
(
    SELECT
        product_name,
        category,
        TRY_CAST(rating AS FLOAT) AS rating,
        TRY_CAST(actual_price AS FLOAT) AS actual_price,

        AVG(TRY_CAST(rating AS FLOAT))
            OVER(PARTITION BY category) AS category_avg_rating,

        (
            SELECT AVG(TRY_CAST(actual_price AS FLOAT))
            FROM amazon_data.dbo.amazon
        ) AS overall_avg_price

    FROM amazon_data.dbo.amazon
)
SELECT *
FROM ProductMetrics
WHERE rating > category_avg_rating
AND actual_price > overall_avg_price;

-- =====================================================
-- Q26: PRODUCTS PRICED ABOVE THEIR CATEGORY AVERAGE
-- Purpose: Display products with prices exceeding category average
-- =====================================================
WITH ProductMetrics AS
(
    SELECT
        product_name,
        category,
        TRY_CAST(actual_price AS FLOAT) AS actual_price,

        AVG(TRY_CAST(actual_price AS FLOAT))
            OVER(PARTITION BY category) AS category_avg_price

    FROM amazon_data.dbo.amazon
)
SELECT *
FROM ProductMetrics
WHERE actual_price > category_avg_price
ORDER BY actual_price DESC;