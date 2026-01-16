-- ============================================
-- STEP 7: VERIFY COMPLETE SETUP (SANITIZED)
-- ============================================

SET NOCOUNT ON; -- Prevents extra "rows affected" messages from cluttering output

PRINT '=== RETAIL DATA WAREHOUSE SETUP VERIFICATION ===';
PRINT 'Generated on: ' + CAST(GETDATE() AS VARCHAR(25));
PRINT '------------------------------------------------';

-- 1. Summary: Count objects by Layer and Type
-- This replaces the multiple UNION ALLs with a dynamic group count
SELECT 
    UPPER(s.name) AS [Layer],
    t.type_desc AS [ObjectType],
    COUNT(*) AS [TotalCount]
FROM sys.objects t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
WHERE s.name IN ('bronze', 'silver', 'gold', 'utils')
GROUP BY s.name, t.type_desc
ORDER BY 
    CASE s.name 
        WHEN 'bronze' THEN 1 
        WHEN 'silver' THEN 2 
        WHEN 'gold'   THEN 3 
        WHEN 'utils'  THEN 4 
    END;

-- 2. Detailed Inventory: List all objects with creation timestamps
-- Added Type column to distinguish between Tables and Views
SELECT 
    s.name AS [Schema],
    t.name AS [ObjectName],
    t.type_desc AS [Type],
    t.create_date AS [CreatedDate]
FROM sys.objects t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
WHERE s.name IN ('bronze', 'silver', 'gold', 'utils')
    AND t.type IN ('U', 'V', 'P') -- U: Table, V: View, P: Stored Proc
ORDER BY [Schema], [ObjectName];

PRINT '------------------------------------------------';
PRINT '=== VERIFICATION COMPLETE ===';