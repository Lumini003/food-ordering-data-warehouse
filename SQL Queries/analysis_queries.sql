SELECT
    dd.year,
    SUM(f.meal_price) AS total_sales
FROM Fact_Orders f
JOIN Dim_Date dd
ON f.date_sk = dd.date_sk
GROUP BY dd.year;


SELECT
    dr.city,
    SUM(f.total_order_amount) AS total_sales
FROM Fact_Orders f
JOIN Dim_Restaurant dr
ON f.restaurant_sk = dr.restaurant_sk
GROUP BY dr.city;


SELECT
    dr.restaurant_type,
    SUM(f.commission_earned) AS total_commission
FROM Fact_Orders f
JOIN Dim_Restaurant dr
ON f.restaurant_sk = dr.restaurant_sk
GROUP BY dr.restaurant_type;


SELECT
    dm.full_name,
    SUM(f.total_order_amount) AS total_spent
FROM Fact_Orders f
JOIN Dim_Member dm
ON f.member_sk = dm.member_sk
GROUP BY dm.full_name;


SELECT
    meal.meal_type,
    SUM(f.meal_price) AS meal_sales
FROM Fact_Orders f
JOIN Dim_Meal meal
ON f.meal_sk = meal.meal_sk
GROUP BY meal.meal_type;