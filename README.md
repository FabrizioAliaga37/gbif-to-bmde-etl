# GBIF to NatureCounts (BMDE) Data Transformation Pipeline

## Overview

This repository provides a production-ready T-SQL pipeline designed to transform biodiversity occurrence data from the Global Biodiversity Information Facility (GBIF) Darwin Core format into the NatureCounts Bird Monitoring Data Exchange (BMDE) schema.

The primary objective is to enable the systematic integration of Canadian bird records published globally into the national monitoring database managed by Birds Canada.

## Project Structure

* **GBIF_to_BMDE_Transform.sql**: The core idempotent transformation script.
* **setup_mock_data.sql**: A comprehensive test suite containing 50+ diverse Canadian records.
* **Automation_Considerations.docx**: A strategic guide regarding large-scale pipeline automation.
* **Implementation_Focus_Areas.docx**: A technical deep dive into data quality and deduplication.
* **run_demo.sh / run_demo.bat**: One-click scripts to run the full simulation.
* **docker-compose.yml**: Configuration file for the SQL Server environment.

---

## Guide for Users: Running the Simulation

This section explains how to run the transformation locally to see the results without needing to write any code.

### Step 1: Install Docker Desktop

Docker is a tool that allows you to run a "virtual" SQL Server on your computer without complicated installation steps.

1. Download Docker Desktop from [docker.com](https://www.docker.com/products/docker-desktop/).
2. Install it and ensure it is running (you should see a small whale icon in your taskbar or menu bar).

### Step 2: Open your Terminal or Command Prompt

1. **Windows**: Press the `Win` key, type "cmd", and press Enter.
2. **Mac**: Press `Cmd + Space`, type "Terminal", and press Enter.

### Step 3: Navigate to this Project Folder

In your terminal, you need to "point" to where you saved this folder.

1. Type `cd ` (with a space at the end).
2. Drag the project folder from your file explorer into the terminal window.
3. Press Enter.

### Step 4: Run the Simulation

Depending on your computer, type one of the following and press Enter:

* **Windows**: `run_demo.bat`
* **Mac**: `bash run_demo.sh`

### Step 5: Review the Results

The script will start the server, load 54 test bird records, and perform the translation. It will print a summary in your terminal showing how many records were successfully processed.

### Step 6: Cleanup

When you are finished, type the following and press Enter to stop the virtual server:
`docker compose down`

---

## Technical Execution Guide (For Developers/DBAs)

### Prerequisites

* Microsoft SQL Server 2019 or higher.
* SQL Server Management Studio (SSMS).
* Docker Desktop (for simulation).

### Option 1: Direct Integration

1. Connect to your SQL Server instance via SSMS.
2. Ensure source data is staged in a table named `dbo.gbif_staging`.
3. Execute `GBIF_to_BMDE_Transform.sql`.

### Option 2: Containerized Execution

1. Execute `docker compose up -d`.
2. Deploy `setup_mock_data.sql` to populate the staging environment.
3. Execute `GBIF_to_BMDE_Transform.sql` to run the transformation.

## Data Quality and Integrity Standards

The pipeline enforces the following validation protocols:

* **Spatial Integrity (EPSG:4326)**: Coordinates are validated against a strict range of -90/90 Latitude and -180/180 Longitude assuming the WGS84 standard.
* **Coordinate Uncertainty**: The script prioritizes `coordinateUncertaintyInMeters` and falls back to `coordinatePrecision`.
* **Temporal Validation (BMDE Split Dates)**: ISO dates are successfully parsed into `YearCollected`, `MonthCollected`, and `DayCollected`. Records with future dates or unparseable formats are automatically rejected.
* **Rejection Logging**: All invalid records are cleanly filtered and written to a diagnostic table (`dbo.bmde_rejection_log`) for monitoring and auditing.
* **Idempotency & Performance**: The script ensures zero duplicate records are created via natural key checks, and establishes a composite index to accelerate species/time-based reporting queries.
