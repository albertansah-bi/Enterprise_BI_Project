/* ===============================================================
   STEP 2: SCHEMA CREATION – MEDALLION ARCHITECTURE
   ---------------------------------------------------------------
   Project Context:
   This step implements the Medallion Architecture for my
   data warehouse project by organizing objects into logical
   schemas that represent data maturity levels.

   Architecture Overview:
   - bronze : Raw, unprocessed source data
   - silver : Cleaned, validated, and conformed data
   - gold   : Business-ready, aggregated, and analytics-ready data
   - utils  : Supporting objects such as ETL logs and procedures

   Design Principles:
   - Schemas are created only if they do not already exist
   - Script is safe for repeated execution
   =============================================================== */

BEGIN TRY
    -- Create Bronze schema (raw ingestion layer)
    IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'bronze')
    BEGIN
        EXEC ('CREATE SCHEMA bronze');
        PRINT 'Schema created: bronze (raw data layer)';
    END
    ELSE
        PRINT 'Schema already exists: bronze';

    -- Create Silver schema (cleansed and validated layer)
    IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'silver')
    BEGIN
        EXEC ('CREATE SCHEMA silver');
        PRINT 'Schema created: silver (cleaned data layer)';
    END
    ELSE
        PRINT 'Schema already exists: silver';

    -- Create Gold schema (business-ready analytics layer)
    IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'gold')
    BEGIN
        EXEC ('CREATE SCHEMA gold');
        PRINT 'Schema created: gold (analytics-ready layer)';
    END
    ELSE
        PRINT 'Schema already exists: gold';

    -- Create Utility schema (ETL support objects)
    IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'utils')
    BEGIN
        EXEC ('CREATE SCHEMA utils');
        PRINT 'Schema created: utils (ETL and logging utilities)';
    END
    ELSE
        PRINT 'Schema already exists: utils';

END TRY
BEGIN CATCH
    /* -----------------------------------------------------------
       Error Handling:
       Provides detailed diagnostic information to support
       troubleshooting and academic evaluation.
       ----------------------------------------------------------- */

    PRINT 'An error occurred while creating Medallion Architecture schemas.';

    PRINT 'Error Number: '   + CAST(ERROR_NUMBER() AS VARCHAR(10));
    PRINT 'Error Severity: ' + CAST(ERROR_SEVERITY() AS VARCHAR(10));
    PRINT 'Error State: '    + CAST(ERROR_STATE() AS VARCHAR(10));
    PRINT 'Error Line: '     + CAST(ERROR_LINE() AS VARCHAR(10));
    PRINT 'Error Message: '  + ERROR_MESSAGE();
END CATCH;
GO

-- Final confirmation
PRINT 'Medallion Architecture schema setup completed for the data warehouse project.';
