-- Initial schema. Select SQLHealDB in SSMS before running this entire batch.
-- All timestamps are UTC. Existing tables are never dropped or replaced.
IF DB_NAME() <> N'SQLHealDB'
    THROW 50001, 'Select SQLHealDB before running this script.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.Jobs (
        JobId         INT IDENTITY(1,1) PRIMARY KEY,
        JobName       NVARCHAR(100) NOT NULL UNIQUE,
        ProcedureName NVARCHAR(257) NOT NULL,
        IsActive      BIT NOT NULL DEFAULT 1,
        IsRetrySafe   BIT NOT NULL DEFAULT 0,
        MaxRetries    INT NOT NULL DEFAULT 0,
        CreatedAt     DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT CK_Jobs_MaxRetries CHECK (MaxRetries BETWEEN 0 AND 3)
    );

    -- Each run, including a retry, gets its own execution record.
    CREATE TABLE dbo.JobExecutions (
        ExecutionId  INT IDENTITY(1,1) PRIMARY KEY,
        JobId        INT NOT NULL REFERENCES dbo.Jobs(JobId),
        Status       VARCHAR(20) NOT NULL DEFAULT 'Running',
        StartTime    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        EndTime      DATETIME2 NULL,
        ErrorMessage NVARCHAR(MAX) NULL,
        ErrorCode    INT NULL,

        CONSTRAINT CK_JobExecutions_Status
            CHECK (Status IN ('Running', 'Success', 'Failed'))
    );

    CREATE INDEX IX_JobExecutions_JobId_StartTime
        ON dbo.JobExecutions (JobId, StartTime DESC);

    -- One incident per original failed execution. Diagnosis can arrive later.
    CREATE TABLE dbo.Incidents (
        IncidentId     INT IDENTITY(1,1) PRIMARY KEY,
        ExecutionId    INT NOT NULL UNIQUE REFERENCES dbo.JobExecutions(ExecutionId),
        RootCause      NVARCHAR(MAX) NULL,
        Recommendation NVARCHAR(MAX) NULL,
        Status         VARCHAR(20) NOT NULL DEFAULT 'Open',
        CreatedAt      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        ResolvedAt     DATETIME2 NULL,

        CONSTRAINT CK_Incidents_Status
            CHECK (Status IN ('Open', 'Recovered', 'Escalated'))
    );

    -- Record the attempt before starting recovery. Link the retry once it starts.
    CREATE TABLE dbo.RecoveryAttempts (
        AttemptId        INT IDENTITY(1,1) PRIMARY KEY,
        IncidentId       INT NOT NULL REFERENCES dbo.Incidents(IncidentId),
        AttemptNumber    INT NOT NULL,
        [Action]         NVARCHAR(100) NOT NULL,
        RetryExecutionId INT NULL REFERENCES dbo.JobExecutions(ExecutionId),
        Result           VARCHAR(20) NOT NULL DEFAULT 'Pending',
        AttemptedAt      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT UQ_RecoveryAttempts_Incident_Attempt
            UNIQUE (IncidentId, AttemptNumber),
        CONSTRAINT CK_RecoveryAttempts_AttemptNumber CHECK (AttemptNumber >= 1),
        CONSTRAINT CK_RecoveryAttempts_Result
            CHECK (Result IN ('Pending', 'Success', 'Failed'))
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
