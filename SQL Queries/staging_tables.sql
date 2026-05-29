SELECT
    r.id AS restaurant_id,
    r.restaurant_name,
    rt.restaurant_type,
    c.city,
    r.income_persentage AS commission_pct
FROM restaurants r
JOIN restaurant_types rt
ON r.restaurant_type_id = rt.id
JOIN cities c
ON r.city_id = c.id;


SELECT
    m.id AS meal_id,
    m.meal_name,
    mt.meal_type,
    st.serve_type,
    m.hot_cold,
    m.price
FROM meals m
JOIN meal_types mt
ON m.meal_type_id = mt.id
JOIN serve_types st
ON m.serve_type_id = st.id;


SELECT
    id AS member_id,
    first_name + ' ' + surname AS full_name,
    sex AS gender,
    email,
    monthly_budget,
    GETDATE() AS effective_date,
    NULL AS expiry_date,
    1 AS is_current
FROM members;