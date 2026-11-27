# Data Validation Rules & Automated QA Specifications (Revised)
## Group Export – Logistics Control Tower

### 1. Scope & Execution Strategy
This document establishes formal validation rules enforced across the ingestion, data modeling, and reporting layers.

---

### 2. Unit Validation Assertions

| Rule ID | Target Entity / Field | Validation Assertion | Expected Result | Handling on Failure |
| :---: | :--- | :--- | :--- | :--- |
| **VR-01** | `Shipment_ID` | Must be non-null, unique, and follow format `EXP-YYYY-XXXXX` | 0 duplicate keys | Drop row with logging if null; alert on duplicates |
| **VR-02** | `Transport_Mode` | Must strictly match `{"Air", "Sea", "Courier", "Sea + Air"}` | 100% categorized | Remap to canonical modes; unmapped $\rightarrow$ `"Unassigned"` |
| **VR-03** | `Container_Load_Type`| Captured as separate field from Mode; values $\in \{"FCL", "LCL", "N/A"\}$ | 100% compliant | Categorized separately from transport mode |
| **VR-04** | `Chronology Guard 1` | `Factory_Dispatch_Date` $\ge$ `Packing_Completed_Date` | True for valid rows | Anomaly count measure flags row; excluded from duration average |
| **VR-05** | `Chronology Guard 2` | `Carting_Port_In_Date` $\ge$ `Factory_Dispatch_Date` | True for valid rows | Excluded from plant-to-gateway transit duration |
| **VR-06** | `Chronology Guard 3` | `LEO_Date` $\ge$ `Carting_Port_In_Date` | True for valid rows | Excluded from customs clearance turnaround |
| **VR-07** | `Chronology Guard 4` | `ATD_Actual_Date` $\ge$ `LEO_Date` | True for valid rows | Excluded from pre-departure port dwell calculation |
| **VR-08** | `Arrival Date Audit` | Check for physical arrival (`ATA`) in source dataset | **0% Present (Missing)** | Flagged as an open data gap; delivery tracked via `Consignment_Status` |
| **VR-09** | `Weight Metrics` | `Gross_Weight_KG` $\ge$ `Net_Weight_KG` $\ge 0$ | True | Replaced with `0.0` or flagged if gross < net |
| **VR-10** | `Referential Integrity`| 100% of `Plant_Code`, `Customer_Key`, `Partner_Key` in fact table must exist in dimensions | 0 unmapped surrogate keys | Enforced via dimension generation from fact / master lists |
