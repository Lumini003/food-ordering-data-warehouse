USE FoodOrderingDW;
GO

CREATE TABLE Fact_Orders
(
    fact_id INT IDENTITY(1,1) PRIMARY KEY,

    date_sk INT,
    member_sk INT,
    restaurant_sk INT,
    meal_sk INT,

    order_id INT,

    meal_price DECIMAL(10,2),
    total_order_amount DECIMAL(10,2),
    commission_earned DECIMAL(10,2),

    accm_txn_create_time DATETIME,
    accm_txn_complete_time DATETIME,
    txn_process_time_hours INT,

    FOREIGN KEY (date_sk) REFERENCES Dim_Date(date_sk),
    FOREIGN KEY (member_sk) REFERENCES Dim_Member(member_sk),
    FOREIGN KEY (restaurant_sk) REFERENCES Dim_Restaurant(restaurant_sk),
    FOREIGN KEY (meal_sk) REFERENCES Dim_Meal(meal_sk)
);