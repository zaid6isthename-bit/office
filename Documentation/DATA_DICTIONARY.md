# Data Dictionary & Source Contract Specification (Phase 2.1 Reconciled)
## Group Export – Logistics Control Tower

### 1. Verified Source Contract Profile (Baseline Snapshot)
- **Total Historical Records**: 4,035 records.
- **Original Columns**: 107 original columns in source workbook.
- **Unique Identifiers**: 100% unique `Shipment_ID` and `Picklist_Number`.
- **Customer Entities**: 34 distinct customer names.
- **Plant Variations**: 11 distinct plant-name variations.
- **Transport Modes**: Strictly `Air`, `Sea`, `Courier`, `Sea + Air`.
- **Container Load Types**: `FCL` and `LCL` are captured in a separate containerization attribute (`Container_Load_Type`).
- **Consignment Status**: Exactly 3,698 `On Time`, 276 `Delayed`, 61 `blank/unclassified`.
- **Performance**: Exactly 2,011 `Passed`, 1,284 `Pending`, 414 `Failed`, 326 `blank`.
- **Shipment Status**: Free-text operational notes with 792 distinct values (not a reliable normalized status).
- **Physical Departure (`ATD`)**: **Missing Data Gap**. Estimated `ETD` exists, but no verified actual vessel/flight departure timestamp exists.
- **Physical Delivery (`ATA`)**: **Missing Data Gap**. Estimated `ETA` exists, but no verified actual arrival date or confirmed physical delivery date exists.
- **GPS Telematics**: None. Zero vehicle coordinates or simulated routes.

---

### 2. Comprehensive Field Taxonomy & Verification Matrix

| Logical Field Name | Original Workbook Display Header | Expected SharePoint Internal Name | Data Type | Transformation / Ingestion Rule | Contract Status | Suitable for KPI Calculations? |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| `Shipment_ID` | `Shipment ID` / `Title` | `Title` / `Shipment_x0020_ID` | `Text` | Trimmed, non-null mandatory primary key. | **Verified** | Yes (Volume counts, distinct shipments) |
| `Picklist_Number` | `Picklist No.` / `Picklist Number` | `Picklist_x0020_No` | `Text` | Trimmed, mandatory operational picking slip ref. | **Verified** | Yes (Operational search, detail register) |
| `Invoice_Number` | `Invoice No.` | `Invoice_x0020_No` | `Text` | Default: `""` if unbilled. | **Verified** | Operational display only |
| `PO_Number` | `PO No.` / `Customer PO` | `PO_x0020_No` | `Text` | Default: `""` if unassigned. | **Verified** | Operational display only |
| `Customer_Code` | `Customer Code` *(Reported in earlier workbook inspection)* | *Unverified* | `Text` | **Pending Verification**: Check completeness, uniqueness, and 1:1 mapping to `Customer_Name` in actual 107-col source. | **UNVERIFIED / PENDING** | Preferred natural key if complete & stable |
| `Customer_Name` | `Customer Name` / `Consignee` | `Customer_x0020_Name` | `Text` | Trimmed, standardized (34 distinct entities). | **Verified** | Yes (Fallback key & customer volume) |
| `Destination_Country` | `Destination Country` / `Country` | `Destination_x0020_Country` | `Text` | Standardized ISO text string. | **Verified** | Yes (Geographic trade corridor analysis) |
| `Plant_Code` | `Plant` / `Origin Plant` | `Plant_x0020_Code` | `Text` | Preserves all 11 source plant variations. | **Verified** | Yes (Plant dispatch performance) |
| `Transport_Mode` | `Mode` / `Transport Mode` | `Transport_x0020_Mode` | `Text` | Strictly normalized: `Air`, `Sea`, `Courier`, `Sea + Air`. | **Verified** | Yes (Modal splits & volume breakdown) |
| `Container_Load_Type`| `FCL/LCL` / `Load Type` | `Container_x0020_Load_x0020_Type`| `Text` | Normalized: `FCL`, `LCL`, `N/A`. | **Verified** | Yes (Containerization & equipment sizing) |
| `Freight_Forwarder` | `Forwarder` / `CHA` | `Freight_x0020_Forwarder` | `Text` | Logistics intermediary entity name. | **Verified** | Yes (Forwarder documentation turnaround) |
| `Carrier_Name` | `Shipping Line` / `Airline` / `Carrier` | `Carrier_x0020_Name` | `Text` | Operating carrier / courier company. | **Verified** | Yes (Partner volume tracking) |
| `Container_Number` | `Container No.` | `Container_x0020_No` | `Text` | Equipment ID or `"N/A"` for Air/Courier. | **Verified** | Operational search only |
| `Vessel_Flight_Name`| `Vessel Name` / `Flight No.` | `Vessel_x0020_Flight_x0020_Name` | `Text` | Vessel / voyage / flight number. | **Verified** | Operational register only |
| `Port_of_Loading` | `Port of Loading` / `POL` | `Port_x0020_of_x0020_Loading` | `Text` | Origin sea / air gateway. | **Verified** | Gateway dwell analysis |
| `Port_of_Discharge`| `Port of Discharge` / `POD` | `Port_x0020_of_x0020_Discharge` | `Text` | Destination sea / air gateway. | **Verified** | Destination analysis |
| `BL_AWB_Number` | `BL No.` / `AWB No.` / `Waybill No.` | `BL_x0020_AWB_x0020_Number` | `Text` | Unified transport document number. | **Verified** | Documentation completeness KPI |
| `Gross_Weight_KG` | `Gross Weight (KG)` | `Gross_x0020_Weight_x0020_KG` | `Decimal` | Clean numeric conversion; defaults to 0.0. | **Verified** | Yes (Total MT & avg weight metrics) |
| `Net_Weight_KG` | `Net Weight (KG)` | `Net_x0020_Weight_x0020_KG` | `Decimal` | Clean numeric conversion; defaults to 0.0. | **Verified** | Yes (Net export mass metrics) |
| `CBM_Volume` | `CBM` / `Volume (CBM)` | `CBM_x0020_Volume` | `Decimal` | Cubic meter volumetric capacity. | **Verified** | Yes (Total volume metrics) |
| `Total_Packages` | `No. of Packages` / `Packages` | `Total_x0020_Packages` | `Int64` | Package count. | **Verified** | Volumetric metrics |
| `Packing_Completed_Date`| `Packing Date` | `Packing_x0020_Date` | `Date` | Safe date parser (purges epoch/strings). | **Verified** | Yes (M1 volume & factory lead time) |
| `Factory_Dispatch_Date` | `Dispatch Date` | `Dispatch_x0020_Date` | `Date` | Safe date parser. | **Verified** | Yes (M2 volume & dispatch dwell) |
| `Carting_Port_In_Date` | `Carting Date` / `Port Gate In` | `Carting_x0020_Date` | `Date` | Safe date parser (N/A for Courier). | **Verified** | Yes (M3 volume & port transit) |
| `Customs_Exam_Date` | `Customs Exam` | `Customs_x0020_Exam_x0020_Date` | `Date` | Safe date parser (conditional inspection). | **Verified** | Yes (M4 volume & exam frequency) |
| `LEO_Date` | `LEO Date` / `Let Export Date` | `LEO_x0020_Date` | `Date` | Safe date parser (Customs clearance). | **Verified** | Yes (M5 volume & customs dwell) |
| `BL_AWB_Issue_Date` | `BL Date` / `AWB Date` | `BL_x0020_AWB_x0020_Issue_x0020_Date` | `Date` | Safe date parser. | **Verified** | Yes (M6 volume & doc release lag) |
| `Terminal_Handover_Date`| `Handover Date` | `Terminal_x0020_Handover_x0020_Date` | `Date` | Safe date parser (N/A for Courier). | **Verified** | Yes (M7 volume & pre-sailing dwell) |
| `ETD_Date` | `ETD` | `ETD_x0020_Date` | `Date` | Estimated departure date (reconciled single field).| **Verified** | Yes (Active calendar relationship key) |
| `ATD_Actual_Date` | **None** | **None** | `Date` | **MISSING IN SOURCE DATA.** | **UNRESOLVED / BLOCKED** | **NO (Cannot calculate departure %)** |
| `ETA_Date` | `ETA` | `ETA_x0020_Date` | `Date` | Estimated arrival date (reconciled single field). | **Verified** | Yes (Schedule monitoring warning) |
| `ATA_Actual_Date` | **None** | **None** | `Date` | **MISSING IN SOURCE DATA.** | **UNRESOLVED / BLOCKED** | **NO (Cannot calculate arrival delivery %)** |
| `Consignment_Status` | `Consignment Status` | `Consignment_x0020_Status` | `Text` | Source values: `On Time` (3,698), `Delayed` (276), blank (61). | **Verified** | Yes (Source-reported Category A status) |
| `Performance` | `Performance` | `Performance` | `Text` | Source values: `Passed` (2,011), `Pending` (1,284), `Failed` (414), blank (326). | **Verified** | Yes (Source-reported Category A performance) |
| `Shipment_Status` | `Shipment Status` | `Shipment_x0020_Status` | `Text` | Operational narrative text (792 distinct notes). | **Verified** | Operational search/notes only (Not for KPIs) |
