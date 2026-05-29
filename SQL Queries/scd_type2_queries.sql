INSERT INTO Dim_Member
(
    member_id,
    full_name,
    gender,
    email,
    city,
    monthly_budget,
    effective_date,
    expiry_date,
    is_current
)
SELECT
    id,
    first_name + ' ' + surname,
    sex,
    email,
    city,
    monthly_budget,
    GETDATE(),
    NULL,
    1
FROM members;


UPDATE Dim_Member
SET
    expiry_date = GETDATE(),
    is_current = 0
WHERE member_id = 1
AND is_current = 1;


INSERT INTO Dim_Member
(
    member_id,
    full_name,
    gender,
    email,
    city,
    monthly_budget,
    effective_date,
    expiry_date,
    is_current
)
VALUES
(
    1,
    'Updated Member',
    'Male',
    'member@email.com',
    'Tel Aviv',
    5000,
    GETDATE(),
    NULL,
    1
);