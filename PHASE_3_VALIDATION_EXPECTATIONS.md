# Phase 3 — Validation Expectations (Power BI Desktop)
## Group Export – Logistics Control Tower

> [!NOTE]
> **Execution Disclosure**: The expected results below are derived from the verified Python test assertions on `SampleData/sample_shipment_tracking_synthetic.csv` (seed 42). **They have NOT yet been executed inside Power BI Desktop** and serve as the exact acceptance criteria for manual verification.

---

## 1. Expected Table Row Counts & Key Uniqueness

| Table Name | Expected Row Count | Primary Key Column | Expected Unique Key Count |
| :--- | :---: | :--- | :---: |
| `fct_ShipmentTracking` | **4,035** | `Shipment_ID` | **4,035** (0 duplicates) |
| `dim_Customer` | **35** (34 customers + 1 fallback) | `Customer_Key` | **35** (0 duplicates) |
| `dim_Plant` | **12** (11 variations + 1 fallback) | `Plant_Code` | **12** (0 duplicates) |
| `dim_CarrierForwarder` | **40** (39 partners + 1 fallback) | `Partner_Key` | **40** (0 duplicates) |
| `dim_Date` | **~2,190+** (`2021-01-01` to `Today + 1yr`) | `Date` | **100% Unique & Contiguous** |
| `dim_MilestoneStatus` | **9** (M1–M7 verified, M8–M9 gaps) | `Milestone_Key` | **9** |

---

## 2. Expected DAX Measure Validation Values (Synthetic Dataset)

When `_Measures` is loaded against `sample_shipment_tracking_synthetic.csv`, verify these exact card values on a test canvas:

| DAX Measure | Expected Value | Verification Purpose |
| :--- | :---: | :--- |
| `[Total Shipments]` | **4,035** | Confirms full row ingestion without truncation. |
| `[Source Consignment On-Time]` | **3,698** | Matches verified source contract count. |
| `[Source Consignment Delayed]` | **276** | Matches verified source contract count. |
| `[Source Consignment Unclassified]` | **61** | Matches verified blank/unclassified count. |
| `[Performance Passed]` | **2,011** | Matches verified source contract count. |
| `[Performance Pending]` | **1,284** | Matches verified source contract count. |
| `[Performance Failed]` | **414** | Matches verified source contract count. |
| `[Performance Unclassified]` | **326** | Matches verified blank/unclassified count. |
| `[Missing Gross Weight Count]` | **72** | Confirms nulls are preserved and NOT silently coerced to `0`. |
| `[Shipments with Recorded Gross Weight]` | **3,963** | `4,035 - 72 = 3,963`. |
| `[Missing ETD Count]` | **61** | Confirms edge-case blank ETD handling. |
| `[Missing ETA Count]` | **61** | Confirms edge-case blank ETA handling. |
| `[Shipments Missing Actual Departure Date]` | **4,035** (100%) | Confirms zero fabricated ATD values. |
| `[Shipments Missing Confirmed Arrival Date]` | **4,035** (100%) | Confirms zero fabricated ATA values. |
| `[Sea Shipments]` + `[Air Shipments]` + `[Courier Shipments]` + `[Sea + Air Shipments]` | **4,035** | Confirms 100% modal coverage with zero unmapped modes. |
