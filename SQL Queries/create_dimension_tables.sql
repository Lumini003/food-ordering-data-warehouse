USE FoodOrderingDW;
GO

CREATE TABLE Dim_Date
(
    date_sk INT IDENTITY(1,1) PRIMARY KEY,
    full_date DATE,
    year INT,
    quarter INT,
    month_name VARCHAR(20),
    day_of_month INT
);

CREATE TABLE Dim_Member
(
    member_sk INT IDENTITY(1,1) PRIMARY KEY,
    member_id INT,
    full_name VARCHAR(100),
    gender VARCHAR(10),
    email VARCHAR(100),
    city VARCHAR(50),
    monthly_budget DECIMAL(10,2),
    effective_date DATE,
    expiry_date DATE,
    is_current BIT
);

CREATE TABLE Dim_Restaurant
(
    restaurant_sk INT IDENTITY(1,1) PRIMARY KEY,
    restaurant_id INT,
    restaurant_name VARCHAR(100),
    restaurant_type VARCHAR(50),
    city VARCHAR(50),
    commission_pct DECIMAL(5,2)
);

CREATE TABLE Dim_Meal
(
    meal_sk INT IDENTITY(1,1) PRIMARY KEY,
    meal_id INT,
    meal_name VARCHAR(100),
    meal_type VARCHAR(50),
    serve_type VARCHAR(50),
    hot_cold VARCHAR(20),
    price DECIMAL(10,2)
);