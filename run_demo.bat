@echo off
setlocal

:: GBIF to BMDE Transformation - One-Click Demo Script (Windows)
:: This script automates the Docker startup and SQL execution.

echo ==========================================================
echo Initializing GBIF to BMDE Transformation Simulation
echo ==========================================================

:: 1. Start Docker
echo Step 1: Starting SQL Server container...
docker compose up -d

:: 2. Wait for SQL Server to be ready
echo Step 2: Waiting for SQL Server to initialize (this may take 20-30 seconds)...
:waitloop
docker exec gbif-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "TestPass123!" -C -Q "SELECT 1" >nul 2>&1
if errorlevel 1 (
    echo .
    timeout /t 5 /nobreak >nul
    goto waitloop
)
echo SQL Server is online.

:: 3. Create Database and Run Scripts
echo Step 3: Creating test database and loading mock data...
docker exec gbif-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "TestPass123!" -C -Q "IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'gbif_test') CREATE DATABASE gbif_test;"
docker exec -i gbif-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "TestPass123!" -C -d gbif_test < setup_mock_data.sql

echo Step 4: Executing transformation logic...
docker exec -i gbif-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "TestPass123!" -C -d gbif_test < GBIF_to_BMDE_Transform.sql

:: 4. Display Results
echo Step 5: Fetching transformation summary...
docker exec gbif-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "TestPass123!" -C -d gbif_test -Q "SET NOCOUNT ON; SELECT 'Total Rows in BMDE Table' AS Label, COUNT(*) AS Value FROM dbo.bmde_observations; SELECT TOP 5 SourceOccurrenceID, SpeciesName, Latitude, Longitude, YearCollected, MonthCollected, DayCollected, ObservationDate FROM dbo.bmde_observations;"

echo ==========================================================
echo Simulation Complete.
echo You can view the 'bmde_observations' table in your SQL tool.
echo To stop the environment, run: docker-compose down
echo ==========================================================
pause
