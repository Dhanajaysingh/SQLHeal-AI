-- Run after procedures.sql. Preserve any existing jobs and retry settings.
IF DB_NAME() <> N'SQLHealDB'
    THROW 50001, 'Select SQLHealDB before registering test jobs.', 1;

IF OBJECT_ID(N'dbo.usp_DailySalesSummary', N'P') IS NULL
    OR OBJECT_ID(N'dbo.usp_InventorySync', N'P') IS NULL
    OR OBJECT_ID(N'dbo.usp_MonthlyReport', N'P') IS NULL
    THROW 50002, 'Run procedures.sql before registering test jobs.', 1;

INSERT INTO dbo.Jobs (JobName, ProcedureName, IsRetrySafe, MaxRetries)
SELECT seed.JobName, seed.ProcedureName, seed.IsRetrySafe, seed.MaxRetries
FROM (VALUES
    (N'DailySalesSummary', N'dbo.usp_DailySalesSummary', 0, 0),
    (N'InventorySync',     N'dbo.usp_InventorySync',     1, 1),
    (N'MonthlyReport',     N'dbo.usp_MonthlyReport',     0, 0)
) AS seed (JobName, ProcedureName, IsRetrySafe, MaxRetries)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Jobs AS j WHERE j.JobName = seed.JobName
);

SELECT JobId, JobName, ProcedureName, IsActive, IsRetrySafe, MaxRetries
FROM dbo.Jobs
WHERE JobName IN (N'DailySalesSummary', N'InventorySync', N'MonthlyReport');
