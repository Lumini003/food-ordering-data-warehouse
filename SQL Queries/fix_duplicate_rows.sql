WITH DuplicateRows AS
(
    SELECT *,
           ROW_NUMBER() OVER
           (
               PARTITION BY
               order_id,
               meal_sk
               ORDER BY fact_id
           ) AS rn
    FROM Fact_Orders
)

DELETE FROM DuplicateRows
WHERE rn > 1;


SELECT
    order_id,
    meal_sk,
    COUNT(*) AS duplicate_count
FROM Fact_Orders
GROUP BY
    order_id,
    meal_sk
HAVING COUNT(*) > 1;