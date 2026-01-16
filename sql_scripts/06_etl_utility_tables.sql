-- ============================================
-- STEP 6: CREATE ETL UTILITY TABLES (Sanitized)
-- ============================================

IF SCHEMA_ID('utils') IS NULL EXEC ('CREATE SCHEMA utils');
GO

CREATE TABLE utils.etl_log (
    LogID            INT IDENTITY(1,1) NOT NULL,
    BatchID          UNIQUEIDENTIFIER DEFAULT NEWID(), -- Better for tracking end-to-end pipeline runs
    ProcessName      VARCHAR(100) NOT NULL,
    StepName         VARCHAR(100),
    StartTime        DATETIME2(7) NOT NULL DEFAULT SYSDATETIME(),
    EndTime          DATETIME2(7),
    [Status]         VARCHAR(20) NOT NULL 
                     CHECK ([Status] IN ('Started', 'Running', 'Success', 'Failed', 'Warning')),
    RowsAffected     INT DEFAULT 0,
    DurationSeconds  AS DATEDIFF(SECOND, StartTime, EndTime),
    
    -- Diagnostic Info
    [Message]        VARCHAR(500),
    ErrorDetails     VARCHAR(MAX),
    ExecutedBy       VARCHAR(100) DEFAULT SUSER_SNAME(),
    Workstation      VARCHAR(100) DEFAULT HOST_NAME(),
    
    -- Metadata for querying
    LoadDate         DATE DEFAULT CAST(SYSDATETIME() AS DATE),
    
    CONSTRAINT PK_etl_log PRIMARY KEY CLUSTERED (LogID)
);
GO

-- Optimized Indexes
CREATE INDEX IX_etl_log_BatchID ON utils.etl_log (BatchID);
CREATE INDEX IX_etl_log_ProcessStatus ON utils.etl_log (ProcessName, [Status], LoadDate);
GO

IF SCHEMA_ID('utils') IS NULL EXEC ('CREATE SCHEMA utils');
GO

CREATE TABLE utils.data_quality_log (
    DQ_ID            INT IDENTITY(1,1) NOT NULL,
    BatchID          UNIQUEIDENTIFIER, -- Links to utils.etl_log for end-to-end lineage
    TableName        VARCHAR(100) NOT NULL,
    ColumnName       VARCHAR(100),
    RuleName         VARCHAR(200) NOT NULL, -- e.g., 'Negative Price Check'
    ErrorDescription VARCHAR(500),
    AffectedRows     INT DEFAULT 0,
    SampleRecordID   VARCHAR(100), -- Can store a PK or GUID for manual investigation
    
    -- Severity levels for alerting (High could trigger an email)
    Severity         VARCHAR(20) NOT NULL 
                     CONSTRAINT DF_DQ_Severity DEFAULT 'Medium'
                     CHECK (Severity IN ('Critical', 'High', 'Medium', 'Low', 'Info')),
    
    CheckTime        DATETIME2(7) NOT NULL DEFAULT SYSDATETIME(),
    
    -- Resolution Workflow
    IsResolved       BIT NOT NULL DEFAULT 0,
    ResolvedDate     DATETIME2(7),
    ResolvedBy       VARCHAR(100),
    ResolutionNotes  VARCHAR(1000),
    
    CONSTRAINT PK_data_quality_log PRIMARY KEY CLUSTERED (DQ_ID)
);
GO

-- Indexes for Dashboard Performance
CREATE INDEX IX_DQ_Status ON utils.data_quality_log (IsResolved, Severity);
CREATE INDEX IX_DQ_Table ON utils.data_quality_log (TableName, CheckTime);
GO