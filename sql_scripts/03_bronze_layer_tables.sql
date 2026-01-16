use RetailDW

/* ===============================================================
   STEP 3: BRONZE LAYER TABLES CREATION
   ---------------------------------------------------------------
   Project Context:
   This step creates the Bronze-layer tables for my data warehouse
   project. The Bronze layer stores raw, source-aligned data with
   minimal transformation and limited validation.

   Design Principles:
   - Tables mirror source-system structures
   - Constraints enforce only universally valid rules
   - ETL metadata supports auditability and lineage
   - Script is safe for repeated execution
   =============================================================== */

BEGIN TRY

    /* ===========================================================
       Bronze Table: sales_raw
       Purpose: Capture raw transactional sales data
       =========================================================== */
    IF NOT EXISTS (
        SELECT 1
        FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        WHERE t.name = 'sales_raw'
          AND s.name = 'bronze'
    )
    BEGIN
        CREATE TABLE bronze.sales_raw
        (
            -- Source System Columns
            TransactionID     INT,
            CustomerID        INT,
            ProductID         INT,
            StoreID           INT,
            SaleDate          DATETIME,
            Quantity          INT,
            UnitPrice         DECIMAL(10,2),
            DiscountPercent   DECIMAL(5,2),
            PaymentMethod     VARCHAR(50),
            RegionCode        VARCHAR(10),

            -- ETL Metadata Columns
            LoadTimestamp     DATETIME DEFAULT GETDATE(),
            SourceFile        VARCHAR(255),
            BatchID           INT DEFAULT 1,

            -- Minimal Data Quality Constraints
            CONSTRAINT CHK_Bronze_Sales_Quantity
                CHECK (Quantity >= 0),

            CONSTRAINT CHK_Bronze_Sales_UnitPrice
                CHECK (UnitPrice >= 0)
        );

        PRINT 'Bronze table created: bronze.sales_raw';
    END
    ELSE
        PRINT 'Bronze table already exists: bronze.sales_raw';


    /* ===========================================================
       Bronze Table: customers_raw
       Purpose: Capture raw customer master data
       =========================================================== */
    IF NOT EXISTS (
        SELECT 1
        FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        WHERE t.name = 'customers_raw'
          AND s.name = 'bronze'
    )
    BEGIN
        CREATE TABLE bronze.customers_raw
        (
            -- Source System Columns
            CustomerID        INT,
            FirstName         VARCHAR(100),
            LastName          VARCHAR(100),
            Email             VARCHAR(255),
            JoinDate          DATE,
            Region            VARCHAR(50),
            Status            VARCHAR(50),
            LastPurchaseDate  DATE,

            -- ETL Metadata Columns
            LoadTimestamp     DATETIME DEFAULT GETDATE(),
            SourceFile        VARCHAR(255),
            BatchID           INT DEFAULT 1,

            -- Minimal Data Quality Constraint
            CONSTRAINT CHK_Bronze_Customers_Email
                CHECK (Email LIKE '%@%.%')
        );

        PRINT 'Bronze table created: bronze.customers_raw';
    END
    ELSE
        PRINT 'Bronze table already exists: bronze.customers_raw';


    /* ===========================================================
       Bronze Table: products_raw
       Purpose: Capture raw product master data
       =========================================================== */
    IF NOT EXISTS (
        SELECT 1
        FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        WHERE t.name = 'products_raw'
          AND s.name = 'bronze'
    )
    BEGIN
        CREATE TABLE bronze.products_raw
        (
            -- Source System Columns
            ProductID        INT,
            ProductName      VARCHAR(255),
            Category         VARCHAR(100),
            SubCategory      VARCHAR(100),
            CostPrice        DECIMAL(10,2),
            SupplierID       INT,
            StockQuantity    INT,
            IsActive         BIT,

            -- ETL Metadata Columns
            LoadTimestamp    DATETIME DEFAULT GETDATE(),
            SourceFile       VARCHAR(255),
            BatchID          INT DEFAULT 1,

            -- Minimal Data Quality Constraints
            CONSTRAINT CHK_Bronze_Products_CostPrice
                CHECK (CostPrice >= 0),

            CONSTRAINT CHK_Bronze_Products_Stock
                CHECK (StockQuantity >= 0)
        );

        PRINT 'Bronze table created: bronze.products_raw';
    END
    ELSE
        PRINT 'Bronze table already exists: bronze.products_raw';

END TRY
BEGIN CATCH
    /* -----------------------------------------------------------
       Error Handling:
       Provides detailed diagnostics to support troubleshooting
       and academic evaluation.
       ----------------------------------------------------------- */

    PRINT 'An error occurred while creating Bronze-layer tables.';

    PRINT 'Error Number: '   + CAST(ERROR_NUMBER() AS VARCHAR(10));
    PRINT 'Error Severity: ' + CAST(ERROR_SEVERITY() AS VARCHAR(10));
    PRINT 'Error State: '    + CAST(ERROR_STATE() AS VARCHAR(10));
    PRINT 'Error Line: '     + CAST(ERROR_LINE() AS VARCHAR(10));
    PRINT 'Error Message: '  + ERROR_MESSAGE();
END CATCH;
GO

PRINT 'STEP 3 completed: All Bronze-layer tables processed successfully.';
