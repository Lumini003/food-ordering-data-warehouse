CREATE TABLE OrderCompletions
(
    order_id INT,
    accm_txn_complete_time DATETIME
);


INSERT INTO OrderCompletions
SELECT TOP 500
    order_id,
    DATEADD
    (
        HOUR,
        ABS(CHECKSUM(NEWID())) % 120 + 24,
        GETDATE()
    )
FROM Fact_Orders;


UPDATE f
SET
    f.accm_txn_complete_time = oc.accm_txn_complete_time,

    f.txn_process_time_hours =
        DATEDIFF
        (
            HOUR,
            f.accm_txn_create_time,
            oc.accm_txn_complete_time
        )
FROM Fact_Orders f
JOIN OrderCompletions oc
ON f.order_id = oc.order_id;