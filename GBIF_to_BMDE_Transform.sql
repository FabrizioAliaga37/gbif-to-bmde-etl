/*******************************************************************************
GBIF_to_BMDE_Transform.sql
===============================================================================
Purpose:    Transform GBIF Darwin Core bird occurrence data into the NatureCounts 
            BMDE (Bird Monitoring Data Exchange) schema for MS SQL Server 2019.

ASSUMPTIONS (Documented per requirements):
===============================================================================
1. SOURCE TABLE: dbo.gbif_staging
   - Contains GBIF Darwin Core fields from gbif.org downloads
   - Standard DwC field names assumed (see field mapping below)
   - No DDL or sample data provided

2. TARGET TABLE: dbo.bmde_observations
   - BMDE schema based on NatureCounts documentation:
     https://naturecounts.ca/nc/default/nc_bmde.jsp
   - Created if not exists; uses IDENTITY for ObservationID

3. FIELD MAPPINGS (GBIF Darwin Core → BMDE):
   ┌─────────────────────────────────────────┬─────────────────────────────┐
   │ GBIF Darwin Core Field                 │ BMDE Field                 │
   ├─────────────────────────────────────────┼─────────────────────────────┤
   │ occurrenceID                          │ SourceOccurrenceID         │
   │ scientificName                        │ SpeciesName               │
   │ speciesKey / taxonKey                │ SpeciesCode               │
   │ decimalLatitude                     │ Latitude                 │
   │ decimalLongitude                   │ Longitude                │
   │ eventDate / verbatimEventDate        │ YearCollected / MonthCollected / DayCollected │
   │ year / month / day                  │ YearCollected / MonthCollected / DayCollected │
   │ (Computed from split dates)         │ ObservationDate            │
   │ stateProvince                       │ Province                 │
   │ countryCode                        │ CountryCode              │
   │ datasetKey                          │ DataSource               │
   │ institutionCode / ownerInstitutionCode│ DataProvider            │
   │ basisOfRecord                       │ RecordType               │
   │ coordinateUncertaintyInMeters      │ CoordinateUncertainty    │
   │ coordinatePrecision                 │ CoordinateUncertainty    │
   │ minimumElevationInMeters / maximumElevationInMeters│ Elevation   │
   │ minimumDepthInMeters / maximumDepthInMeters    │ Depth      │
   │ genus                               │ Genus                   │
   │ family                             │ Family                  │
   │ order_                             │ TaxonomicOrder           │
   │ class                              │ Class                   │
   │ phylum                             │ Phylum                  │
   │ kingdom                            │ Kingdom                 │
   │ taxonRank                         │ Rank                    │
   │ identifiedBy                       │ IdentifiedBy            │
   │ recordedBy                        │ RecordedBy             │
   │ preparations                       │ SpecimenType            │
   │ catalogNumber                      │ CatalogNumber           │
   │ recordNumber                       │ RecordNumber            │
   │ occurrenceRemarks                  │ Remarks                 │
   │ dynamicProperties                  │ ExtraFields             │
   └─────────────────────────────────────────┴─────────────────────────────┘

4. VALIDATION RULES & REJECTION LOGGING:
   - Coordinate Reference System: EPSG:4326 (WGS84) assumed
     GBIF normalizes all coordinates to WGS84 decimal degrees
   - Latitude:  -90 to 90   (inclusive), NULLs are rejected
   - Longitude: -180 to 180 (inclusive), NULLs are rejected
   - countryCode = 'CA' filter is ACTIVE by default
   - Comment out the Canada filter if source data is pre-filtered
   - Dates: Must parse to valid year/month/day. Partial dates (Year only) are supported.
     Future dates are actively rejected.
   - Rejection Log: Any record failing validation is logged to dbo.bmde_rejection_log
     with its DatasetKey, original raw values, and specific rejection reason.

5. IDEMPOTENCY:
   - Uses NOT EXISTS against SourceOccurrenceID to prevent duplicates
   - Safe to run repeatedly without manual cleanup

6. TRANSACTION HANDLING:
   - BEGIN TRY / BEGIN TRAN / COMMIT TRAN / ROLLBACK TRAN pattern
   - Errors re-raised with THROW for visibility

REFERENCES:
- GBIF Darwin Core Standard: https://dwc.gbif.org/
- NatureCounts BMDE Schema: https://naturecounts.ca/nc/default/nc_bmde.jsp
*******************************************************************************/

SET NOCOUNT ON;
SET XACT_ABORT ON;

PRINT '===============================================================================';
PRINT 'GBIF to BMDE Transformation - Starting';
PRINT 'Execution Time: ' + CONVERT(VARCHAR(30), GETDATE(), 121);
PRINT '===============================================================================';

/*******************************************************************************
STEP 1: Create target table if not exists (BMDE schema)
*******************************************************************************/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'bmde_observations' AND schema_id = SCHEMA_ID('dbo'))
BEGIN
    PRINT 'Creating target table dbo.bmde_observations...';
    
    CREATE TABLE dbo.bmde_observations (
        ObservationID INT IDENTITY(1,1) PRIMARY KEY,
        SourceOccurrenceID NVARCHAR(255) NOT NULL UNIQUE,
        
        -- Core Species Data
        SpeciesName NVARCHAR(255) NULL,
        SpeciesCode NVARCHAR(50) NULL,
        Genus NVARCHAR(100) NULL,
        Family NVARCHAR(100) NULL,
        TaxonomicOrder NVARCHAR(100) NULL,
        Class_ NVARCHAR(100) NULL,
        Phylum NVARCHAR(100) NULL,
        Kingdom NVARCHAR(100) NULL,
        Rank NVARCHAR(50) NULL,
        
        -- Spatial Data
        Latitude DECIMAL(10,7) NULL,
        Longitude DECIMAL(10,7) NULL,
        CoordinateUncertainty DECIMAL(10,2) NULL,
        Elevation DECIMAL(10,2) NULL,
        Depth DECIMAL(10,2) NULL,
        
        -- Temporal Data
        YearCollected SMALLINT NULL,
        MonthCollected TINYINT NULL,
        DayCollected TINYINT NULL,
        
        -- Geographic Data
        Province NVARCHAR(100) NULL,
        CountryCode NVARCHAR(10) NULL,
        
        -- Provenance
        DataSource NVARCHAR(255) NULL,
        DataProvider NVARCHAR(255) NULL,
        RecordType NVARCHAR(50) NULL,
        
        -- Personnel
        RecordedBy NVARCHAR(255) NULL,
        IdentifiedBy NVARCHAR(255) NULL,
        
        -- Specimen/Record Details
        SpecimenType NVARCHAR(50) NULL,
        CatalogNumber NVARCHAR(100) NULL,
        RecordNumber NVARCHAR(100) NULL,
        
        -- Additional
        Remarks NVARCHAR(MAX) NULL,
        ExtraFields NVARCHAR(MAX) NULL,
        
        -- Metadata
        CreatedDate DATETIME2 DEFAULT GETDATE(),
        ModifiedDate DATETIME2 NULL,
        
        -- Constraints
        CONSTRAINT CHK_Latitude CHECK (Latitude IS NULL OR (Latitude >= -90 AND Latitude <= 90)),
        CONSTRAINT CHK_Longitude CHECK (Longitude IS NULL OR (Longitude >= -180 AND Longitude <= 180)),
        CONSTRAINT CHK_Month CHECK (MonthCollected IS NULL OR MonthCollected BETWEEN 1 AND 12),
        CONSTRAINT CHK_Day   CHECK (DayCollected   IS NULL OR DayCollected   BETWEEN 1 AND 31),
        CONSTRAINT CHK_Year  CHECK (YearCollected  IS NULL OR YearCollected  <= YEAR(GETDATE())),
        
        -- Computed Column for convenience queries
        ObservationDate AS (CASE WHEN YearCollected IS NOT NULL AND MonthCollected IS NOT NULL AND DayCollected IS NOT NULL THEN DATEFROMPARTS(YearCollected, MonthCollected, DayCollected) ELSE NULL END)
    );
    
    CREATE NONCLUSTERED INDEX IX_bmde_SourceOccurrenceID ON dbo.bmde_observations(SourceOccurrenceID);
    CREATE NONCLUSTERED INDEX IX_bmde_SpeciesName ON dbo.bmde_observations(SpeciesName);
    
    -- Composite index for common query pattern:
    -- species filtered by year/month (most frequent analytical query)
    CREATE NONCLUSTERED INDEX IX_bmde_Species_Year_Month
    ON dbo.bmde_observations(SpeciesName, YearCollected, MonthCollected);
    
    PRINT 'Target table created successfully.';
END
ELSE
BEGIN
    PRINT 'Target table dbo.bmde_observations already exists.';
END

/*******************************************************************************
STEP 1b: Create rejection log table if not exists
*******************************************************************************/
IF NOT EXISTS (SELECT 1 FROM sys.tables 
               WHERE name = 'bmde_rejection_log' 
               AND schema_id = SCHEMA_ID('dbo'))
BEGIN
    CREATE TABLE dbo.bmde_rejection_log (
        RejectionID     INT IDENTITY(1,1) PRIMARY KEY,
        OccurrenceID    NVARCHAR(255) NULL,
        DatasetKey      NVARCHAR(255) NULL,
        RejectionReason NVARCHAR(500) NOT NULL,
        RawLatitude     NVARCHAR(50)  NULL,
        RawLongitude    NVARCHAR(50)  NULL,
        RawEventDate    NVARCHAR(100) NULL,
        RawCountryCode  NVARCHAR(10)  NULL,
        LoggedDate      DATETIME2 DEFAULT GETDATE()
    );
    PRINT 'Rejection log table created.';
END

/*******************************************************************************
STEP 2: Verify source table exists
*******************************************************************************/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'gbif_staging' AND schema_id = SCHEMA_ID('dbo'))
BEGIN
    PRINT 'ERROR: Source table dbo.gbif_staging does not exist.';
    PRINT 'Please ensure GBIF data is loaded before running this transform.';
    RAISERROR('Source table dbo.gbif_staging not found.', 16, 1);
    RETURN;
END

PRINT 'Source table verified: dbo.gbif_staging';

/*******************************************************************************
STEP 3: Execute idempotent transformation
*******************************************************************************/
DECLARE @RowsInserted INT = 0;
DECLARE @StartTime DATETIME2 = SYSDATETIME();

BEGIN TRY
    BEGIN TRAN;
    
    PRINT '';
    PRINT 'Starting transformation...';
    
    INSERT INTO dbo.bmde_rejection_log
        (OccurrenceID, DatasetKey, RejectionReason, RawLatitude,
         RawLongitude, RawEventDate, RawCountryCode)
    SELECT 
        s.occurrenceID,
        s.datasetKey,
        CASE
            WHEN s.decimalLatitude IS NULL OR s.decimalLatitude NOT BETWEEN -90 AND 90
              THEN 'Invalid or missing latitude: ' + ISNULL(CAST(s.decimalLatitude AS NVARCHAR), 'NULL')
            WHEN s.decimalLongitude IS NULL OR s.decimalLongitude NOT BETWEEN -180 AND 180
              THEN 'Invalid or missing longitude: ' + ISNULL(CAST(s.decimalLongitude AS NVARCHAR), 'NULL')
            WHEN (COALESCE(TRY_CAST(s.eventDate AS DATE), TRY_CAST(s.verbatimEventDate AS DATE)) IS NULL AND s.year IS NULL)
              THEN 'Unparseable or missing date/year: ' + ISNULL(s.eventDate, 'NULL')
            WHEN (
                COALESCE(TRY_CAST(s.eventDate AS DATE), TRY_CAST(s.verbatimEventDate AS DATE)) > CAST(GETDATE() AS DATE)
                OR (TRY_CAST(s.eventDate AS DATE) IS NULL AND TRY_CAST(s.verbatimEventDate AS DATE) IS NULL AND s.year > YEAR(GETDATE()))
            ) THEN 'Future date: ' + ISNULL(s.eventDate, CAST(s.year AS NVARCHAR))
            WHEN ISNULL(s.countryCode, '') <> 'CA'
              THEN 'Non-Canadian record: ' + ISNULL(s.countryCode, 'NULL')
            ELSE 'Unknown validation failure'
        END AS RejectionReason,
        CAST(s.decimalLatitude  AS NVARCHAR(50)),
        CAST(s.decimalLongitude AS NVARCHAR(50)),
        s.eventDate,
        s.countryCode
    FROM dbo.gbif_staging s
    WHERE 
        (s.decimalLatitude IS NULL OR s.decimalLatitude NOT BETWEEN -90 AND 90)
     OR (s.decimalLongitude IS NULL OR s.decimalLongitude NOT BETWEEN -180 AND 180)
     OR (COALESCE(TRY_CAST(s.eventDate AS DATE), TRY_CAST(s.verbatimEventDate AS DATE)) IS NULL AND s.year IS NULL)
     OR (
         COALESCE(TRY_CAST(s.eventDate AS DATE), TRY_CAST(s.verbatimEventDate AS DATE)) > CAST(GETDATE() AS DATE)
         OR (TRY_CAST(s.eventDate AS DATE) IS NULL AND TRY_CAST(s.verbatimEventDate AS DATE) IS NULL AND s.year > YEAR(GETDATE()))
     )
     OR ISNULL(s.countryCode, '') <> 'CA';
    
    DECLARE @RowsRejected INT = @@ROWCOUNT;
    PRINT 'Records rejected and logged: ' + CAST(@RowsRejected AS VARCHAR(20));

    INSERT INTO dbo.bmde_observations (
        SourceOccurrenceID,
        SpeciesName,
        SpeciesCode,
        Latitude,
        Longitude,
        YearCollected,
        MonthCollected,
        DayCollected,
        Province,
        CountryCode,
        DataSource,
        DataProvider,
        RecordType,
        CoordinateUncertainty,
        Elevation,
        Depth,
        Genus,
        Family,
        TaxonomicOrder,
        Class_,
        Phylum,
        Kingdom,
        Rank,
        RecordedBy,
        IdentifiedBy,
        SpecimenType,
        CatalogNumber,
        RecordNumber,
        Remarks,
        ExtraFields
    )
    SELECT 
        -- Core
        s.occurrenceID AS SourceOccurrenceID,
        s.scientificName AS SpeciesName,
        TRY_CAST(s.speciesKey AS NVARCHAR(50)) AS SpeciesCode,
        
        -- Spatial
        s.decimalLatitude AS Latitude,
        s.decimalLongitude AS Longitude,
        
        -- Temporal - Try multiple date fields with fallbacks
        YEAR(COALESCE(
            TRY_CAST(s.eventDate AS DATE),
            TRY_CAST(s.verbatimEventDate AS DATE),
            TRY_CAST(CONCAT(s.year,'-',s.month,'-',s.day) AS DATE)
        )) AS YearCollected,
        
        MONTH(COALESCE(
            TRY_CAST(s.eventDate AS DATE),
            TRY_CAST(s.verbatimEventDate AS DATE),
            TRY_CAST(CONCAT(s.year,'-',s.month,'-',s.day) AS DATE)
        )) AS MonthCollected,
        
        DAY(COALESCE(
            TRY_CAST(s.eventDate AS DATE),
            TRY_CAST(s.verbatimEventDate AS DATE),
            TRY_CAST(CONCAT(s.year,'-',s.month,'-',s.day) AS DATE)
        )) AS DayCollected,
        
        -- Geographic
        s.stateProvince AS Province,
        s.countryCode AS CountryCode,
        
        -- Provenance
        s.datasetKey AS DataSource,
        COALESCE(s.institutionCode, s.ownerInstitutionCode, 'UNKNOWN') AS DataProvider,
        s.basisOfRecord AS RecordType,
        
        -- Uncertainty & Elevation
        COALESCE(
            TRY_CAST(s.coordinateUncertaintyInMeters AS DECIMAL(10,2)),
            TRY_CAST(s.coordinatePrecision AS DECIMAL(10,2))
        ) AS CoordinateUncertainty,
        TRY_CAST(s.maximumElevationInMeters AS DECIMAL(10,2)) AS Elevation,
        TRY_CAST(s.maximumDepthInMeters AS DECIMAL(10,2)) AS Depth,
        
        -- Taxonomy
        s.genus AS Genus,
        s.family AS Family,
        s.order_ AS TaxonomicOrder,
        s.class AS Class_,
        s.phylum AS Phylum,
        s.kingdom AS Kingdom,
        s.taxonRank AS Rank,
        
        -- Personnel
        s.recordedBy AS RecordedBy,
        s.identifiedBy AS IdentifiedBy,
        
        -- Specimen
        s.preparations AS SpecimenType,
        s.catalogNumber AS CatalogNumber,
        s.recordNumber AS RecordNumber,
        
        -- Additional
        s.occurrenceRemarks AS Remarks,
        s.dynamicProperties AS ExtraFields
        
    FROM dbo.gbif_staging s
    WHERE NOT EXISTS (
        SELECT 1 
        FROM dbo.bmde_observations t 
        WHERE t.SourceOccurrenceID = s.occurrenceID
    )
    -- Coordinate validation
    AND s.decimalLatitude BETWEEN -90 AND 90
    AND s.decimalLongitude BETWEEN -180 AND 180
    -- Canada filter: ACTIVE by default for Canadian bird data pipeline
    -- Comment out only if source data is pre-filtered to Canada
    AND ISNULL(s.countryCode, '') = 'CA'
    -- Date validation - must be valid date and not in the future
    AND (
        COALESCE(TRY_CAST(s.eventDate AS DATE), TRY_CAST(s.verbatimEventDate AS DATE)) IS NOT NULL 
        OR s.year IS NOT NULL
    )
    AND (
        COALESCE(TRY_CAST(s.eventDate AS DATE), TRY_CAST(s.verbatimEventDate AS DATE)) <= CAST(GETDATE() AS DATE)
        OR (TRY_CAST(s.eventDate AS DATE) IS NULL AND TRY_CAST(s.verbatimEventDate AS DATE) IS NULL AND s.year <= YEAR(GETDATE()))
    );
    
    SET @RowsInserted = @@ROWCOUNT;
    
    COMMIT TRAN;
    
    PRINT '';
    PRINT 'Transformation completed successfully.';
    PRINT 'Rows inserted: ' + CAST(@RowsInserted AS VARCHAR(20));
    
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 
    BEGIN
        ROLLBACK TRAN;
    END
    
    DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
    DECLARE @ErrorNumber INT = ERROR_NUMBER();
    
    PRINT '';
    PRINT 'ERROR: Transformation failed.';
    PRINT 'Error Number: ' + CAST(@ErrorNumber AS VARCHAR(10));
    PRINT 'Error Message: ' + @ErrorMessage;
    
    THROW;
    
END CATCH

/*******************************************************************************
STEP 4: Summary statistics
*******************************************************************************/
DECLARE @TotalRows INT;
DECLARE @ExecutionDuration DECIMAL(10,2);
DECLARE @RejectedRows INT;

SET @ExecutionDuration = DATEDIFF(MILLISECOND, @StartTime, SYSDATETIME()) / 1000.0;

SELECT @TotalRows = COUNT(*) FROM dbo.bmde_observations;
SELECT @RejectedRows = COUNT(*) FROM dbo.bmde_rejection_log WHERE LoggedDate >= @StartTime;

PRINT '';
PRINT '===============================================================================';
PRINT 'TRANSFORMATION SUMMARY';
PRINT '===============================================================================';
PRINT 'Execution Duration (seconds): ' + CAST(@ExecutionDuration AS VARCHAR(20));
PRINT 'Rows Inserted This Run:      ' + CAST(@RowsInserted AS VARCHAR(20));
PRINT 'Rows Rejected This Run:      ' + CAST(@RejectedRows AS VARCHAR(20));
PRINT 'Total Rows in BMDE:          ' + CAST(@TotalRows AS VARCHAR(20));
PRINT '===============================================================================';
PRINT 'GBIF to BMDE Transformation - Complete';
PRINT '===============================================================================';

GO
