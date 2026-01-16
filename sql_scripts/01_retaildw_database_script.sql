/* ===============================================================
   STEP 1: DATABASE CREATION – RetailDW
   ---------------------------------------------------------------
   Project Context:
   This script initializes the RetailDW database for my
   data warehouse project. It is designed to be safe for
   deployment in academic, development, or shared environments.

   Design Principles:
   - Do NOT drop existing databases
   - Create the database only if it does not already exist
   - Provide clear status and error feedback
   - Use explicit file configuration for transparency

   Before Execution:
   - Verify that the file paths exist on the target SQL Server
   - Adjust size and growth settings as required by policy
   =============================================================== */

USE master;
GO

BEGIN TRY
    -- Check whether the RetailDW database already exists
    IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = 'RetailDW')
    BEGIN
        PRINT 'RetailDW database not found. Beginning creation process...';

        -- Create the RetailDW database with defined data and log files
        CREATE DATABASE RetailDW
        ON PRIMARY
        (
            NAME = 'RetailDW_Data',
            -- Update this path to match your SQL Server data directory
            FILENAME = 'C:\RetailDW\RetailDW.mdf',
            SIZE = 100MB,
            MAXSIZE = UNLIMITED,
            FILEGROWTH = 50MB
        )
        LOG ON
        (
            NAME = 'RetailDW_Log',
            -- Update this path to match your SQL Server log directory
            FILENAME = 'C:\RetailDW\RetailDW.ldf',
            SIZE = 50MB,
            MAXSIZE = 2GB,
            FILEGROWTH = 25MB
        );

        PRINT 'RetailDW database created successfully for the data warehouse project.';
    END
    ELSE
    BEGIN
        -- Database already exists; no action taken
        PRINT 'RetailDW database already exists. No changes were made.';
    END
END TRY
BEGIN CATCH
    /* -----------------------------------------------------------
       Error Handling:
       Capture and report detailed error information to support
       troubleshooting and academic review.
       ----------------------------------------------------------- */

    PRINT 'An error occurred while attempting to create the RetailDW database.';

    PRINT 'Error Number: '   + CAST(ERROR_NUMBER() AS VARCHAR(10));
    PRINT 'Error Severity: ' + CAST(ERROR_SEVERITY() AS VARCHAR(10));
    PRINT 'Error State: '    + CAST(ERROR_STATE() AS VARCHAR(10));
    PRINT 'Error Line: '     + CAST(ERROR_LINE() AS VARCHAR(10));
    PRINT 'Error Message: '  + ERROR_MESSAGE();
END CATCH;
GO
