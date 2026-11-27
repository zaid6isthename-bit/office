# Power Query M Technical Audit (Phase 2.1 Reconciled)
## Group Export – Logistics Control Tower

### 1. Executive Summary & Audit Scope
A line-by-line static audit of all Power Query M scripts in `PowerQuery/` was performed for Phase 2.1 by the Principal Power BI Solution Architect & Senior M Engineer.

Seven M scripts were evaluated:
1. `fnGetSharePointList.pq` (Parameterized Connector & Dynamic Fallback)
2. `fct_ShipmentTracking.pq` (Central Fact Table Transformation - 32 Columns)
3. `dim_Date.pq` (Dynamic Date Dimension)
4. `dim_Customer.pq` (Customer Dimension - 34 Unique Keys)
5. `dim_Plant.pq` (Plant Dimension - 11 Variations)
6. `dim_CarrierForwarder.pq` (Logistics Partner Dimension - 39 Unique Keys)
7. `dim_MilestoneStatus.pq` (Milestone Reference Dimension - M1..M7 Verified)

---

### 2. Comprehensive Query-by-Query Evaluation

#### 2.1. `fnGetSharePointList.pq`
- **Function Signature**: `(siteUrl as text, listName as text, optional offlineMode as nullable logical, optional fallbackCsv as nullable text) as table`
- **Dynamic CSV Reader**: Removed hardcoded column count `Columns=31`. Reads dynamically using standard M CSV options.
- **Portability**: Uses relative path `"SampleData/sample_shipment_tracking_synthetic.csv"` as fallback when `fallbackCsv` is null. Zero personal developer paths.

#### 2.2. `fct_ShipmentTracking.pq`
- **Grain**: Exactly 1 row per unique shipment (`Shipment_ID`).
- **Remediations in Phase 2.1**:
  - **Removed `ATD_Actual_Date`**: Actual departure timestamp is unverified in source.
  - **Renamed `ETD_Date` and `ETA_Date`**: Reconciled single-field nomenclature; removed false "Baseline" designations.
  - **Milestone Evaluation**: `Last_Recorded_Milestone` evaluates strictly verified non-null timestamps (M1 through M7).
  - **Preserves Source Statuses**: `Consignment_Status` (On Time, Delayed, blank), `Performance` (Passed, Pending, Failed, blank), and `Shipment_Status` (792 descriptions).

#### 2.3. `dim_Customer.pq`
- **Grain**: Strictly 1 row per distinct `Customer_Name` (34 unique customers).
- Enforces strict 1-to-many relationship integrity by ensuring `Customer_Key` is 100% distinct.

#### 2.4. `dim_Plant.pq`
- **Grain**: Strictly 1 row per distinct `Plant_Code` (11 plant variations).
- Fully dynamic; no hardcoded regional assumptions.

#### 2.5. `dim_CarrierForwarder.pq`
- **Grain**: Strictly 1 row per distinct partner entity (39 unique entities).
- Uses `Table.Group` to aggregate roles, eliminating partner key collisions.

#### 2.6. `dim_Date.pq`
- Contiguous daily calendar from `2021-01-01` to `Today + 365 days`. Configurable fiscal start month (`pFiscalYearStartMonth`).

#### 2.7. `dim_MilestoneStatus.pq`
- Explicitly flags M1 to M7 as **VERIFIED (Recorded in Source)**, and M8 ATD and M9 ATA as **MISSING DATA GAPS (Unverified in Source)**.

---

### 3. Query Dependencies & Lineage

```mermaid
flowchart TD
    ParamURL["pSharePointSiteURL"] --> fnGetList["fnGetSharePointList"]
    ParamName["pSharePointListName"] --> fnGetList
    ParamOffline["pOfflineMode"] --> fnGetList
    ParamCsv["pFallbackCsvPath"] --> fnGetList
    
    fnGetList --> fct["fct_ShipmentTracking (32 Cols)"]
    
    fct --> dimCust["dim_Customer (34 Keys)"]
    fct --> dimPlant["dim_Plant (11 Keys)"]
    fct --> dimLSP["dim_CarrierForwarder (39 Keys)"]
    
    ParamFiscal["pFiscalYearStartMonth"] --> dimDate["dim_Date"]
    dimMS["dim_MilestoneStatus"]
    
    dimDate -.->|Active: ETD_Date / Inactive: Dispatch| fct
    dimCust -.->|1 to * (Customer_Key)| fct
    dimPlant -.->|1 to * (Plant_Code)| fct
    dimLSP -.->|1 to * (Partner_Key)| fct
```
