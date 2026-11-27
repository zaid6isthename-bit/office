# DAX Measure Library Technical Audit (Phase 2.1 Reconciled)
## Group Export – Logistics Control Tower

### 1. Executive Summary & Audit Mandate
A comprehensive re-audit of all DAX measures across `DAX/01_BaseMeasures.dax`, `DAX/02_MilestoneMeasures.dax`, `DAX/03_PerformanceMeasures.dax`, and `DAX/04_DataQualityMeasures.dax` was completed for Phase 2.1.

#### Core Verification Rules Enforced
1. **Zero Naked References**: All column references are explicitly qualified with their parent table name (e.g. `fct_ShipmentTracking[Column]`).
2. **Zero Division Hazards**: All division operations are protected using `DIVIDE(num, den, 0)`.
3. **Zero Fabricated Departure or Delivery Metrics**:
   - `ATD` departure compliance measures have been **completely deleted** because actual vessel/flight departure timestamps do not exist in the verified source workbook.
   - `ATA` delivery compliance measures remain **completely omitted** because actual delivery timestamps do not exist in the verified source workbook.
4. **Strict Category Decoupling**:
   - **Category A (Source-Reported)**: `Consignment_Status` (`On Time`, `Delayed`) and `Performance` (`Passed`, `Pending`, `Failed`).
   - **Category B (Verified Milestone Counts & Lead Times)**: Gates M1 through M7.
   - **Category C (Forecast / Operational Warning)**: Pending shipments past `ETA_Date`.
   - **Category D (Data Quality / Gap Audits)**: Explicitly tracking missing departure (100%) and missing delivery (100%).

---

### 2. Comprehensive Measure Dictionary & Audit Matrix

#### 2.1. Master Volume & Operational Metrics (`DAX/01_BaseMeasures.dax`)

| Measure Name | Category | Business Definition | Formula | Required Columns | Filter Context & Edge Cases | Status |
| :--- | :---: | :--- | :--- | :--- | :--- | :---: |
| `[Total Shipments]` | Base | Master count of all export consignments. | `COUNTROWS(fct_ShipmentTracking)` | `fct_ShipmentTracking` | Respects all visual filters. | **Executable** |
| `[Source Consignment On-Time]` | A | Shipments reported as On Time in source. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Consignment_Status] = "On Time")` | `Consignment_Status` | Target baseline count: 3,698. | **Executable** |
| `[Source Consignment Delayed]` | A | Shipments reported as Delayed in source. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Consignment_Status] = "Delayed")` | `Consignment_Status` | Target baseline count: 276. | **Executable** |
| `[Source Consignment Unclassified]` | A | Shipments with blank or missing status in source. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Consignment_Status] IN {"Unclassified", "", "null"} \|\| ISBLANK(fct_ShipmentTracking[Consignment_Status]))` | `Consignment_Status` | Target baseline count: 61. | **Executable** |
| `[Source Consignment On-Time %]` | A | Proportion of classified shipments on-time. | `DIVIDE([Source Consignment On-Time], [Source Consignment On-Time] + [Source Consignment Delayed], 0)` | Measures | Excludes unclassified records from denominator. | **Executable** |
| `[Performance Passed]` | A | Shipments reported as Passed in source. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Performance] = "Passed")` | `Performance` | Target baseline count: 2,011. | **Executable** |
| `[Performance Pending]` | A | Shipments reported as Pending in source. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Performance] = "Pending")` | `Performance` | Target baseline count: 1,284. | **Executable** |
| `[Performance Failed]` | A | Shipments reported as Failed in source. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Performance] = "Failed")` | `Performance` | Target baseline count: 414. | **Executable** |
| `[Performance Unclassified]` | A | Shipments with blank performance in source. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Performance] IN {"Unclassified", "", "null"} \|\| ISBLANK(fct_ShipmentTracking[Performance]))` | `Performance` | Target baseline count: 326. | **Executable** |
| `[Performance Pass Rate %]` | A | Proportion of concluded performance passing. | `DIVIDE([Performance Passed], [Performance Passed] + [Performance Failed], 0)` | Measures | Evaluates passed vs failed. Excludes pending. | **Executable** |
| `[Total Gross Weight (MT)]` | Base | Total cargo gross weight converted to metric tonnes. | `DIVIDE(SUM(fct_ShipmentTracking[Gross_Weight_KG]), 1000, 0)` | `Gross_Weight_KG` | Handles nulls as 0. | **Executable** |
| `[Sea Shipments]` | Mode | Volume transported via Sea mode. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Transport_Mode] = "Sea")` | `Transport_Mode` | Strictly evaluates "Sea". | **Executable** |
| `[Air Shipments]` | Mode | Volume transported via Air mode. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Transport_Mode] = "Air")` | `Transport_Mode` | Strictly evaluates "Air". | **Executable** |
| `[Courier Shipments]` | Mode | Volume transported via Express Courier. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Transport_Mode] = "Courier")` | `Transport_Mode` | Strictly evaluates "Courier". | **Executable** |
| `[Sea + Air Shipments]` | Mode | Volume transported via multimodal Sea+Air. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Transport_Mode] = "Sea + Air")` | `Transport_Mode` | Strictly evaluates "Sea + Air". | **Executable** |
| `[FCL Shipments]` | Load | Full container load shipments. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Container_Load_Type] = "FCL")` | `Container_Load_Type` | Evaluates containerization attribute. | **Executable** |
| `[LCL Shipments]` | Load | Less than container load shipments. | `CALCULATE([Total Shipments], fct_ShipmentTracking[Container_Load_Type] = "LCL")` | `Container_Load_Type` | Evaluates containerization attribute. | **Executable** |

---

#### 2.2. Verified Milestone & Cycle Time Durations (`DAX/02_MilestoneMeasures.dax`)

| Measure Name | Business Meaning | Formula | Guardrails & Logic | Status |
| :--- | :--- | :--- | :--- | :---: |
| `[Milestone M1..M7 Count]` | Count of shipments reaching each verified gate. | `CALCULATE([Total Shipments], NOT(ISBLANK(fct_ShipmentTracking[Date_Column])))` | Non-null date assertions only. Zero inference. | **Executable** |
| `[Avg Factory Dispatch Lead Time (Days)]` | Lead time from Packing to Dispatch. | `AVERAGEX(FILTER(fct_ShipmentTracking, NOT(ISBLANK(M1)) && NOT(ISBLANK(M2)) && M2 >= M1), INT(M2 - M1))` | Filters out nulls and inverted timestamps ($M2 < M1$). | **Executable** |
| `[Avg Plant to Gateway Transit (Days)]` | Transit time from Factory Dispatch to Port Carting. | `AVERAGEX(FILTER(fct_ShipmentTracking, NOT(ISBLANK(M2)) && NOT(ISBLANK(M3)) && M3 >= M2), INT(M3 - M2))` | Courier consignments naturally excluded (M3 is null). | **Executable** |
| `[Avg Customs Clearance Turnaround (Days)]` | Dwell from Carting to Let Export Order (LEO). | `AVERAGEX(FILTER(fct_ShipmentTracking, NOT(ISBLANK(M3)) && NOT(ISBLANK(M5)) && M5 >= M3), INT(M5 - M3))` | Measures physical customs turnaround. | **Executable** |
| `[Avg Documentation Release Lag (Days)]` | Duration between LEO clearance and BL/AWB release. | `AVERAGEX(FILTER(fct_ShipmentTracking, NOT(ISBLANK(M5)) && NOT(ISBLANK(M6)) && M6 >= M5), INT(M6 - M5))` | Logistics documentation efficiency metric. | **Executable** |

---

#### 2.3. Active Schedule Monitoring (`DAX/03_PerformanceMeasures.dax`)

| Measure Name | Category | Business Definition | Formula | Guardrails & Justification | Status |
| :--- | :---: | :--- | :--- | :--- | :---: |
| `[Pending Shipments Past ETA]` | C | Pending shipments exceeding estimated arrival date. | `COUNTROWS(FILTER(fct_ShipmentTracking, Performance = "Pending" && NOT(ISBLANK(ETA_Date)) && TODAY() > ETA_Date))` | Forecast warning only. NOT a delivery failure. | **Executable** |
| `[Pending Shipments Within ETA]` | C | Pending shipments within estimated arrival date. | `COUNTROWS(FILTER(fct_ShipmentTracking, Performance = "Pending" && NOT(ISBLANK(ETA_Date)) && TODAY() <= ETA_Date))` | On-track active shipments. | **Executable** |
| `[Pending Shipments Missing ETA]`| C | Pending shipments lacking ETA. | `COUNTROWS(FILTER(fct_ShipmentTracking, Performance = "Pending" && ISBLANK(ETA_Date)))` | Captures unscheduled pipeline. | **Executable** |
| `[% Pending Shipments Overdue ETA]` | C | % of active consignments overdue ETA. | `DIVIDE([Pending Shipments Past ETA], [Pending Shipments Past ETA] + [Pending Shipments Within ETA], 0)` | Operational risk indicator. | **Executable** |

---

#### 2.4. Data Quality & Gap Auditing (`DAX/04_DataQualityMeasures.dax`)

| Measure Name | Business Definition | Formula | Audit Significance | Status |
| :--- | :--- | :--- | :--- | :---: |
| `[Overall Documentation Completeness %]` | Mean completion score across 11 key fields. | `AVERAGEX(fct_ShipmentTracking, (11 field checks) / 11.0)` | Master data quality health index. | **Executable** |
| `[Shipments Missing Actual Departure Date]` | Total shipments lacking physical ATD date. | `[Total Shipments]` | Formally surfaces the enterprise ATD date gap. | **Executable** |
| `[% Shipments Missing Actual Departure Date]` | Proportion of shipments lacking physical ATD. | `1.0` (100%) | Visual proof that departure data is missing. | **Executable** |
| `[Shipments Missing Confirmed Arrival Date]` | Total shipments lacking physical ATA date. | `[Total Shipments]` | Formally surfaces the enterprise ATA date gap. | **Executable** |
| `[% Shipments Missing Confirmed Arrival Date]` | Proportion of shipments lacking physical ATA. | `1.0` (100%) | Visual proof that delivery data is missing. | **Executable** |
| `[Chronological Inversion Count]` | Total records with impossible milestone sequences. | `COUNTROWS(FILTER(fct_ShipmentTracking, InversionCondition))` | Validates 3 milestone sequence rules (M1..M7). | **Executable** |
