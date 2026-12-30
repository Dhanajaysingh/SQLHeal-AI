-- Run the entire script in SQLHealDB. NOEXEC guards the batches after GO.
IF DB_NAME() <> N'SQLHealDB'
BEGIN
    PRINT 'Skipped test procedures. Select SQLHealDB and run the full script.';
    SET NOEXEC ON;
END;
GO

-- Attempt 0 is the original run. Positive numbers represent retries.
CREATE OR ALTER PROCEDURE dbo.usp_DailySalesSummary
    @AttemptNumber INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    WAITFOR DELAY '00:00:02';
    SELECT N'Daily sales summary completed.' AS [Message];
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_InventorySync
    @AttemptNumber INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    IF @AttemptNumber = 0
        THROW 50010, 'Simulated temporary inventory synchronization failure.', 1;

    SELECT N'Inventory synchronized.' AS [Message];
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_MonthlyReport
    @AttemptNumber INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    THROW 50011, 'Simulated failure: required reporting table is missing.', 1;
END;
GO

SET NOEXEC OFF;
GO

-- Optional manual checks after review. Run individually.
-- EXEC dbo.usp_DailySalesSummary;                 -- Success after two seconds
-- EXEC dbo.usp_InventorySync;                     -- Error 50010
-- EXEC dbo.usp_InventorySync @AttemptNumber = 1;  -- Success
-- EXEC dbo.usp_MonthlyReport;                     -- Error 50011
