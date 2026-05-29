DECLARE @StartDate DATE = '2020-01-01';
DECLARE @EndDate DATE = '2020-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO Dim_Date
    (
        full_date,
        year,
        quarter,
        month_name,
        day_of_month
    )
    VALUES
    (
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        DATENAME(MONTH, @StartDate),
        DAY(@StartDate)
    );

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END