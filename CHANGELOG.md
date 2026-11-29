# Changelog: Group Export – Logistics Control Tower

All notable refinements, corrections, and architectural alignments applied to the development workspace are documented herein.

---

### [2026-11-29] - Legrand Brand Theme Alignment (Minimal White / Grey / Red)
- Created `Themes/Legrand_Minimal_Theme.json` (`#F7F8FA` canvas, `#FFFFFF` cards, `#E5E7EB` subtle borders, `#E30613` Legrand Red primary accent, `#2D3138` / `#6B7280` neutral greys) and removed `ControlTower_DarkNavy_Theme.json`.
- Updated `PHASE_3_IMPLEMENTATION_GUIDE.md`, `README.md`, and the interactive simulation to reflect the minimal Legrand corporate identity.

### [2026-11-27] - Raw Data & Descriptive Analysis Alignment (No Performance or Data Quality Analysis)
- Removed `DAX/03_PerformanceMeasures.dax` and `DAX/04_DataQualityMeasures.dax`, and removed KPI pass-rate / on-time percentage scorecards from `DAX/01_BaseMeasures.dax`, leaving strictly raw counts, volumetrics, entity counts, and raw source field distributions.
- Removed `Responsible_Dept` from `PowerQuery/dim_MilestoneStatus.pq`.
- Updated `PHASE_3_MODEL_CONFIGURATION.md`, `PHASE_3_REPORT_BUILD_GUIDE.md`, `PHASE_3_VALIDATION_EXPECTATIONS.md`, and the interactive simulation to present raw data and descriptive breakdowns only (Page 4 is **Entity & Volume Breakdown**).

### [2026-11-27] - Production Readiness Conversion (SharePoint Live Pipeline)

#### 1. Synthetic Fallback Purged from Production Power Query
- **Removed Synthetic Dependencies**: Purged `pOfflineMode`, `pFallbackCsvPath`, and `SampleData/sample_shipment_tracking_synthetic.csv` fallback from `PowerQuery/fnGetSharePointList.pq` and `PowerQuery/fct_ShipmentTracking.pq`.
- **Standardized Production Parameters**: Switched to `p_SharePointSiteUrl`, `p_SharePointListName`, and `p_FiscalYearStartMonth`.
- **Schema & Customer Code Discovery**: Added `PowerQuery/qry_SharePoint_SchemaDiscovery.pq` and `PowerQuery/qry_CustomerCode_Validation.pq` to inspect live SharePoint columns, flag missing mandatory fields, and audit `Customer Code` completeness/1:1 stability.

#### 2. Star Schema Expansion & DAX Completion
- **Separated Dimensions**: Replaced `dim_CarrierForwarder.pq` with dedicated `dim_Forwarder.pq`, `dim_Carrier.pq`, and `dim_TransportMode.pq`. Updated `DataModel/STAR_SCHEMA_SPECIFICATION.md` and `PHASE_3_MODEL_CONFIGURATION.md` to 7 relationships.
- **Completed DAX Measures (`DAX/01_BaseMeasures.dax`)**: Added `[Source Consignment Delayed %]`, `[Distinct Customers]`, `[Distinct Plants]`, `[Distinct Forwarders]`, `[Distinct Carriers]`, and `[Distinct Shipment Statuses]`.

#### 3. Production Deliverables Created
- Created `PRODUCTION_SETUP_GUIDE.md`, `PRODUCTION_VALIDATION_CHECKLIST.md`, and `KNOWN_LIMITATIONS.md`.
- Updated `README.md`, `PHASE_3_REPORT_BUILD_GUIDE.md`, and `CHANGELOG.md`.

---

### [2026-11-27] - Phase 3 Power BI Desktop Implementation Package

#### 0. Customer Code Discrepancy Investigation
- **Finding**: Earlier workbook inspection identified a `Customer Code` field, but the actual 107-column source workbook/inventory is not present in the workspace. Marked `Customer_Code` as **UNVERIFIED / PENDING** in `Documentation/DATA_DICTIONARY.md`, `DataModel/STAR_SCHEMA_SPECIFICATION.md`, `PHASE_3_IMPLEMENTATION_GUIDE.md`, and `OPEN_QUESTIONS.md`.
- **Decision**: Retained `Customer_Name` / deterministic `Customer_Key` for the offline synthetic model without inventing `Customer_Code` values; documented exact criteria for promoting `Customer_Code` to the natural key if verified complete and stable in the live source.

#### 1. Pre-Implementation Code Fixes
- **Null Preservation for Volumetrics (`PowerQuery/fct_ShipmentTracking.pq`)**: Removed silent coercion of missing `Gross_Weight_KG`, `Net_Weight_KG`, `CBM_Volume`, and `Total_Packages` to `0.0`. Nulls are preserved; added `[Shipments with Recorded Gross Weight]`, `[Missing Gross Weight Count]`, and `[% Missing Gross Weight]` in DAX.
- **Customer Dimension Key Fix (`PowerQuery/dim_Customer.pq`)**: Fixed `CombinedWithDefault` referencing `DistinctCustomers` instead of `AddCustomerKey`, ensuring all 34 customer rows retain their `Customer_Key`. Documented decision to use `Customer_Name` until an ERP `Customer_Code` is verified.
- **Controlled Plant Normalization (`PowerQuery/dim_Plant.pq`)**: Preserved all 11 raw `Plant_Code` values as primary keys while adding provisional `Normalized_Plant_Group` and `Mapping_Status` columns.
- **Role-Playing Date Measure (`DAX/02_MilestoneMeasures.dax`)**: Added `[Dispatched Shipments (By Dispatch Date)]` using `USERELATIONSHIP(dim_Date[Date], fct_ShipmentTracking[Factory_Dispatch_Date])`.
- **Synthetic Null Injection (`SampleData/Generate_Synthetic_Data.py`)**: Regenerated `sample_shipment_tracking_synthetic.csv` with 72 missing gross weight records to validate null preservation.

#### 2. Phase 3 Implementation Deliverables Created
- Created `PHASE_3_IMPLEMENTATION_GUIDE.md`
- Created `PHASE_3_MODEL_CONFIGURATION.md`
- Created `PHASE_3_REPORT_BUILD_GUIDE.md`
- Created `PHASE_3_VALIDATION_EXPECTATIONS.md`

---

### [2026-11-11] - Phase 2.1 Final Defect Reconciliation & Evidence-Based Sign-Off

#### 1. Actual Departure Date (ATD) Elimination (DEF-12)
- Re-audited the source workbook contract and confirmed that no actual vessel or aircraft departure timestamp column exists.
- Completely purged all ATD departure compliance measures from `DAX/01_BaseMeasures.dax`, `DAX/02_MilestoneMeasures.dax`, and `DAX/03_PerformanceMeasures.dax`.
- Removed `ATD_Actual_Date` from `fct_ShipmentTracking.pq` and synthetic CSV test fixture.
- Added data gap audit measure `[Shipments Missing Actual Departure Date]` (100% gap indicator).

#### 2. Baseline ETA / ETD Field Name Reconciliation (DEF-13)
- Confirmed that "Baseline ETA" is merely an alias for the single source field `ETA`.
- Renamed `ETA_Baseline_Date` $\rightarrow$ `ETA_Date` and `ETD_Baseline_Date` $\rightarrow$ `ETD_Date` across all `.pq`, `.dax`, `.py`, `.csv`, and `.md` files.

#### 3. Schema & Cardinality Reconciliation (DEF-14)
- Reconciled synthetic schema to 32 columns (added `Performance` and `Shipment_Status`; removed `ATD_Actual_Date`).
- Aligned `Shipment_Status` cardinality from 1,100 to exactly 792 distinct values to match source workbook profile.
- Created `AUDIT/PHASE_2_1_RECONCILIATION.md` detailing the 3-phase schema evolution, source traceability, and test evidence.

---

### [2026-11-11] - Phase 2 Deep Technical Audit & Validation
- Aligned `Consignment_Status` with verified source counts: 3,698 On Time, 276 Delayed, 61 blank.
- Added verified source attribute `Performance`: 2,011 Passed, 1,284 Pending, 414 Failed, 326 blank.
- Added operational attribute `Shipment_Status` (~792 free-text descriptions).
- Upgraded synthetic generator to output exactly 34 customer entities and 11 plant-name variations.
- Resolved Many-to-Many duplicate customer key bug in `dim_Customer.pq` (DEF-01).
- Resolved partner key collision in `dim_CarrierForwarder.pq` (DEF-02).
- Parameterized CSV path and removed hardcoded column count in `fnGetSharePointList.pq` (DEF-07, DEF-08).
- Generated complete 10-document technical audit library in `AUDIT/`.

---

### [2026-11-11] - Phase 1 Architecture & Business Assumption Correction
- Standardized transport modes strictly to `Air`, `Sea`, `Courier`, and `Sea + Air`.
- Extracted `Container_Load_Type` (`FCL`, `LCL`, `N/A`) as a separate attribute.
- Removed fabricated `ATA_Actual_Date` and delivery calculations.
- Replaced hardcoded SLAs with configurable parameters awaiting business confirmation.
- Made fiscal calendar start month configurable via parameter.
- Established mode-specific milestone applicability matrix in `dim_MilestoneStatus`.
