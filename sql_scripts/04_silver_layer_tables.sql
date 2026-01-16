use RetailDW

/* ===============================================================
   STEP 4: SILVER LAYER TABLE CREATION
   ---------------------------------------------------------------
   Project Context:
   This step creates the Silver-layer tables for my data warehouse
   project. The Silver layer contains cleaned, standardized, and
   enriched data derived from the Bronze layer.

   Design Characteristics:
   - Surrogate keys for dimensional modeling
   - SCD Type 2 support for historical tracking
   - Computed columns for analytical convenience
   - Stronger data quality rules than Bronze
   =============================================================== */

BEGIN TRY

    /* ===========================================================
       Silver Dimension: Customers
       =========================================================== */
    IF NOT EXISTS (
        SELECT 1 FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        WHERE t.name = 'dim_customers' AND s.name = 'silver'
    )
    BEGIN
        CREATE TABLE silver.dim_customers
        (
            -- Surrogate Key
            CustomerSK INT IDENTITY(1,1) PRIMARY KEY,

            -- Business Key
            CustomerID INT NOT NULL,

            -- Customer Attributes
            FirstName VARCHAR(100),
            LastName VARCHAR(100),
            FullName AS (FirstName + ' ' + LastName),
            Email VARCHAR(255),

            -- Temporal Attributes
            JoinDate DATE,
            CustomerRegion VARCHAR(50),
            Status VARCHAR(50),
            CustomerSinceYears AS DATEDIFF(YEAR, JoinDate, GETDATE()),

            -- Data Quality Flags
            IsActive BIT DEFAULT 1,
            IsValidEmail BIT,

            -- SCD Type 2 Columns
            ValidFrom DATETIME DEFAULT GETDATE(),
            ValidTo DATETIME DEFAULT '9999-12-31',
            IsCurrent BIT DEFAULT 1,

            -- Audit Columns
            CreatedDate DATETIME DEFAULT GETDATE(),
            ModifiedDate DATETIME DEFAULT GETDATE(),

            -- Indexes
            INDEX IX_Silver_Customers_CustomerID (CustomerID),
            INDEX IX_Silver_Customers_Email (Email)
        );

        PRINT 'Silver table created: silver.dim_customers';
    END
    ELSE
        PRINT 'Silver table already exists: silver.dim_customers';


    /* ===========================================================
       Silver Dimension: Products
       =========================================================== */
    IF NOT EXISTS (
        SELECT 1 FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        WHERE t.name = 'dim_products' AND s.name = 'silver'
    )
    BEGIN
        CREATE TABLE silver.dim_products
        (
            ProductSK INT IDENTITY(1,1) PRIMARY KEY,
            ProductID INT NOT NULL,
            ProductName VARCHAR(255),
            Category VARCHAR(100),
            SubCategory VARCHAR(100),
            CostPrice DECIMAL(10,2),
            SupplierID INT,
            StockQuantity INT,
            IsActive BIT,

            -- Enriched Attribute
            Margin DECIMAL(10,2),

            -- SCD Type 2 Columns
            ValidFrom DATETIME DEFAULT GETDATE(),
            ValidTo DATETIME DEFAULT '9999-12-31',
            IsCurrent BIT DEFAULT 1,

            -- Audit
            CreatedDate DATETIME DEFAULT GETDATE(),

            -- Indexes
            INDEX IX_Silver_Products_ProductID (ProductID),
            INDEX IX_Silver_Products_Category (Category)
        );

        PRINT 'Silver table created: silver.dim_products';
    END
    ELSE
        PRINT 'Silver table already exists: silver.dim_products';


    /* ===========================================================
       Silver Fact: Sales Transactions
       =========================================================== */
    IF NOT EXISTS (
        SELECT 1 FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        WHERE t.name = 'fact_sales' AND s.name = 'silver'
    )
    BEGIN
        CREATE TABLE silver.fact_sales
        (
            -- Surrogate Key
            SalesSK BIGINT IDENTITY(1,1) PRIMARY KEY,

            -- Transaction Details
            TransactionID INT,
            SaleDate DATE,
            Quantity INT,
            UnitPrice DECIMAL(10,2),
            DiscountPercent DECIMAL(5,2),

            -- Calculated Measures
            DiscountAmount AS ROUND(UnitPrice * Quantity * DiscountPercent, 2),
            GrossAmount AS (UnitPrice * Quantity),
            TotalAmount AS ROUND(UnitPrice * Quantity * (1 - DiscountPercent), 2),

            -- Dimension References (natural keys)
            CustomerID INT,
            ProductID INT,
            StoreID INT,

            -- Additional Attributes
            PaymentMethod VARCHAR(50),
            RegionCode VARCHAR(10),

            -- Time Intelligence Columns
            [Year] AS YEAR(SaleDate),
            [Month] AS MONTH(SaleDate),
            DayOfWeek AS DATENAME(WEEKDAY, SaleDate),

            -- Data Quality
            IsValid BIT DEFAULT 1,
            ValidationNotes VARCHAR(500),

            -- Audit
            LoadTimestamp DATETIME DEFAULT GETDATE(),

            -- Indexes
            INDEX IX_Silver_Sales_SaleDate (SaleDate),
            INDEX IX_Silver_Sales_CustomerID (CustomerID),
            INDEX IX_Silver_Sales_ProductID (ProductID),

            -- Constraints
            CONSTRAINT CHK_Silver_Sales_Quantity CHECK (Quantity > 0),
            CONSTRAINT CHK_Silver_Sales_UnitPrice CHECK (UnitPrice > 0)
        );

        PRINT 'Silver table created: silver.fact_sales';
    END
    ELSE
        PRINT 'Silver table already exists: silver.fact_sales';


    /* ===========================================================
       Silver Dimension: Date
       =========================================================== */
    IF NOT EXISTS (
        SELECT 1 FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        WHERE t.name = 'dim_date' AND s.name = 'silver'
    )
    BEGIN
        CREATE TABLE silver.dim_date
        (
            DateKey INT PRIMARY KEY,
            FullDate DATE UNIQUE,

            Year INT,
            YearQuarter VARCHAR(10),
            YearMonth VARCHAR(20),

            Quarter INT,
            QuarterName VARCHAR(10),

            Month INT,
            MonthName VARCHAR(20),
            MonthShortName CHAR(3),

            WeekOfYear INT,
            WeekOfMonth INT,

            DayOfMonth INT,
            DayOfYear INT,
            DayOfWeek INT,
            DayName VARCHAR(20),
            DayShortName CHAR(3),

            IsWeekday BIT,
            IsWeekend BIT,
            IsHoliday BIT DEFAULT 0,
            HolidayName VARCHAR(50),

            FiscalYear INT,
            FiscalQuarter INT,
            FiscalMonth INT,

            -- Indexes
            INDEX IX_Silver_Date_FullDate (FullDate),
            INDEX IX_Silver_Date_YearMonth (Year, Month)
        );

        PRINT 'Silver table created: silver.dim_date';
    END
    ELSE
        PRINT 'Silver table already exists: silver.dim_date';

END TRY
BEGIN CATCH
    PRINT 'An error occurred while creating Silver-layer tables.';

    PRINT 'Error Number: '   + CAST(ERROR_NUMBER() AS VARCHAR(10));
    PRINT 'Error Severity: ' + CAST(ERROR_SEVERITY() AS VARCHAR(10));
    PRINT 'Error State: '    + CAST(ERROR_STATE() AS VARCHAR(10));
    PRINT 'Error Line: '     + CAST(ERROR_LINE() AS VARCHAR(10));
    PRINT 'Error Message: '  + ERROR_MESSAGE();
END CATCH;
GO

PRINT 'STEP 4 completed: Silver layer tables processed successfully.';
