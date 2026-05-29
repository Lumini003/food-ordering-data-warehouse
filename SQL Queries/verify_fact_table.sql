SELECT TOP 10
    dd.full_date,
    dm.full_name,
    dr.restaurant_name,
    meal.meal_name,
    f.meal_price,
    f.total_order_amount,
    f.commission_earned
FROM Fact_Orders f
JOIN Dim_Date dd
ON f.date_sk = dd.date_sk
JOIN Dim_Member dm
ON f.member_sk = dm.member_sk
JOIN Dim_Restaurant dr
ON f.restaurant_sk = dr.restaurant_sk
JOIN Dim_Meal meal
ON f.meal_sk = meal.meal_sk;


SELECT *
FROM Fact_Orders f
LEFT JOIN Dim_Date d
ON f.date_sk = d.date_sk
WHERE d.date_sk IS NULL;