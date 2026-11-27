# Baseline Data Quality & Profiling Report (Revised)
## Group Export – Logistics Control Tower

### 1. Executive Summary
An architectural audit of the export tracking dataset (~107 source columns, ~4,035 historical rows) was conducted. This revised report documents identified data limitations, separates source-reported classifications from calculated metrics, and details engineered mitigations.

---

### 2. Verified Data Realities & Identified Gaps

| Category | Observed Source Reality | Risk / Impact | Engineered Mitigation |
| :--- | :--- | :--- | :--- |
| **Transport Modalities** | Source contains exactly `Air`, `Sea`, `Courier`, `Sea + Air`. `FCL/LCL` is a separate containerization field. | Misclassifying FCL/LCL as modes distorts volume and modal analytics. | Separated into `Transport_Mode` (`Air`, `Sea`, `Courier`, `Sea + Air`) and `Container_Load_Type` (`FCL`, `LCL`, `N/A`). |
| **Actual Arrival (`ATA`)** | **The source workbook does NOT contain a verified ATA (Actual Arrival) date field or confirmed delivery date.** | Delivery performance cannot be independently calculated from physical arrival timestamps. | Flagged as an **Unresolved Missing Data Requirement**. Removed `ATA_Actual_Date` from the model; rely on source-reported `Consignment Status` while tracking missing delivery confirmation. |
| **Status Classification** | Operational data includes a text column `Consignment Status` (e.g. `Delivered`, `In Transit`, `Customs Hold`). | Conflating source-reported status with independent SLA calculations creates confusion. | Maintained `Consignment_Status` as a source-reported attribute. Separate DAX measures compute independent departure and milestone performance. |
| **Unapproved SLA Assumptions** | SLA buffers (e.g., 1-day grace period, 3-day factory dwell, 5-day customs dwell) were previously assumed. | Applying unauthorized SLAs misrepresents operational performance. | Replaced all hardcoded thresholds with **configurable business-rule parameters** tagged as "Awaiting Business Confirmation". |
| **Date Sanitation** | Text entries like `"TBD"`, `"TBA"`, `"N/A"`, or epoch dates (`1900-01-01`). | Model refresh failures during type conversion to `Date`. | `fnSafeDateParser`: Coerces invalid strings and out-of-range dates to `null` cleanly without erroring. |
| **Milestone Applicability** | Courier consignments do not undergo standard seaport carting, customs examination, or terminal handover. | Forcing courier shipments through seaport gates generates false milestone bottleneck alerts. | Defined mode-specific milestone applicability rules (`dim_MilestoneStatus`). |
| **SharePoint Pagination** | Large list (~4,035 records, growing past 5,000 threshold). | Potential query throttling or incomplete page fetches. | Highlighted as requiring empirical load testing on the live tenant rather than assuming automatic bypass. |

---

### 3. Data Completeness & Integrity Framework

The semantic model tracks data completeness across verified mandatory fields:

```dax
[Overall Data Completeness %] = 
AVERAGEX(
    fct_ShipmentTracking,
    (
        IF(NOT ISBLANK(fct_ShipmentTracking[Shipment_ID]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[Customer_Name]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[Plant_Code]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[Transport_Mode]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[Carrier_Name]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[BL_AWB_Number]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[ETD_Baseline_Date]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[ETA_Baseline_Date]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[Factory_Dispatch_Date]), 1, 0) +
        IF(NOT ISBLANK(fct_ShipmentTracking[Consignment_Status]), 1, 0)
    ) / 10.0
)
```
