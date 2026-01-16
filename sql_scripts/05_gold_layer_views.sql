-- ============================================
-- VIEW: gold.vw_sales_summary
-- DESCRIPTION: Denormalized sales data for BI reporting.
-- ============================================
CREATE OR ALTER VIEW gold.vw_sales_summary
WITH SCHEMABINDING 
AS
SELECT 
    -- Date Dimensions
    dd.FullDate,
    dd.[Year],
    dd.[Quarter],
    dd.MonthName,
    dd.DayName,
    
    -- Customer Dimensions
    dc.CustomerID,
    ISNULL(dc.FullName, 'Unknown') AS CustomerName,
    dc.CustomerRegion,
    dc.[Status] AS CustomerStatus,
    
    -- Product Dimensions
    dp.ProductID,
    dp.ProductName,
    dp.Category,
    dp.SubCategory,
    
    -- Sales Facts
    fs.TransactionID,
    fs.Quantity,
    fs.UnitPrice,
    fs.DiscountAmount,
    fs.GrossAmount,
    fs.TotalAmount,
    
    -- Calculated Business Metrics (Defensive Logic)
    (fs.UnitPrice - ISNULL(dp.CostPrice, 0)) AS UnitProfit,
    (fs.UnitPrice - ISNULL(dp.CostPrice, 0)) * fs.Quantity AS LineProfit,
    
    -- Margin calculation with NULLIF to prevent Divide-by-Zero
    CAST(
        (fs.UnitPrice - ISNULL(dp.CostPrice, 0)) / NULLIF(fs.UnitPrice, 0) * 100 
    AS DECIMAL(10,2)) AS MarginPercent,
    
    -- Business Segments
    CASE 
        WHEN fs.TotalAmount > 200 THEN 'Premium'
        WHEN fs.TotalAmount > 50 THEN 'Standard'
        ELSE 'Basic'
    END AS TransactionSegment,
    
    CASE 
        WHEN dd.IsWeekend = 1 THEN 'Weekend'
        ELSE 'Weekday'
    END AS DayType
FROM silver.fact_sales fs
INNER JOIN silver.dim_customers dc 
    ON fs.CustomerID = dc.CustomerID 
    AND dc.IsCurrent = 1
INNER JOIN silver.dim_products dp 
    ON fs.ProductID = dp.ProductID 
    AND dp.IsCurrent = 1
INNER JOIN silver.dim_date dd 
    ON fs.SaleDate = dd.FullDate
WHERE fs.IsValid = 1;
GO

-- ============================================
-- VIEW: gold.vw_daily_performance
-- DESCRIPTION: Aggregated daily KPIs for executive dashboards.
-- ============================================
CREATE OR ALTER VIEW gold.vw_daily_performance
AS
SELECT 
    FullDate,
    [Year],
    MonthName,
    DayName,
    COUNT(DISTINCT TransactionID) AS TotalTransactions,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(Quantity) AS TotalUnitsSold,
    SUM(TotalAmount) AS DailyRevenue,
    SUM(LineProfit) AS DailyProfit,
    
    -- Key Performance Indicators
    CAST(AVG(TotalAmount) AS DECIMAL(10,2)) AS AvgTransactionValue,
    
    -- Margin: (Total Profit / Total Revenue)
    ISNULL(CAST(SUM(LineProfit) / NULLIF(SUM(TotalAmount), 0) * 100 AS DECIMAL(10,2)), 0) AS DailyMarginPercent,
    
    -- Discount Rate: (Total Discounts / Total Gross)
    ISNULL(CAST(SUM(DiscountAmount) / NULLIF(SUM(GrossAmount), 0) * 100 AS DECIMAL(10,2)), 0) AS DiscountRatePercent
FROM gold.vw_sales_summary
GROUP BY FullDate, [Year], MonthName, DayName;
GO