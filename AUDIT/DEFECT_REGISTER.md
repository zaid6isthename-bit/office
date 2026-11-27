# Defect Register (Phase 2.1 Reconciled)
## Group Export – Logistics Control Tower

This register documents all technical defects, data mismatches, semantic vulnerabilities, and architecture bugs discovered, tracked, and remediated across Phase 2 and Phase 2.1.

---

### Defect Summary Matrix

| Defect ID | Category | Severity | Summary | Status | Verified Resolution |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **DEF-01** | Data Model | **CRITICAL** | Duplicate Customer Keys in `dim_Customer` causing Many-to-Many cardinality fault. | **RESOLVED** | Removed `Destination_Country` from `dim_Customer`. Dimension is distinct strictly on `Customer_Name`. 34 unique keys verified. |
| **DEF-02** | Data Model | **HIGH** | Duplicate Partner Key collision in `dim_CarrierForwarder` when entity is both Forwarder and Carrier. | **RESOLVED** | Refactored `dim_CarrierForwarder.pq` to group by `Partner_Name`, combining roles. 39 unique keys verified. |
| **DEF-03** | Source Contract | **HIGH** | Missing `Performance` source field (`Passed`, `Pending`, `Failed`, blank). | **RESOLVED** | Added `Performance` to synthetic data, M transformations, and DAX measures. |
| **DEF-04** | Source Contract | **HIGH** | `Consignment Status` values were incorrectly assumed as "Delivered"/"In Transit" instead of "On Time"/"Delayed"/blank. | **RESOLVED** | Aligned `Consignment_Status` exactly with verified profile: 3,698 On Time, 276 Delayed, 61 blank/unclassified. |
| **DEF-05** | DAX Logic | **HIGH** | DAX measures filtered on non-existent value `Consignment_Status = "Delivered"`. | **RESOLVED** | Replaced with verified source measures: `[Source Consignment On-Time]`, `[Source Consignment Delayed]`, `[Performance Passed]`, etc. |
| **DEF-06** | Data Quality | **HIGH** | Raw `Shipment Status` (~792 free-text values) was missing as an attribute. | **RESOLVED** | Added `Shipment_Status` as a descriptive operational text column. Barred from KPI calculations. |
| **DEF-07** | Security | **MEDIUM** | Hardcoded personal file path in `fnGetSharePointList.pq`. | **RESOLVED** | Parameterized path via `pFallbackCsvPath` with relative fallback `"SampleData/sample_shipment_tracking_synthetic.csv"`. |
| **DEF-08** | Power Query | **MEDIUM** | Hardcoded `Columns=31` in `Csv.Document` call in `fnGetSharePointList.pq`. | **RESOLVED** | Removed fixed column count; reads dynamically based on CSV header schema. |
| **DEF-09** | Synthetic Data | **MEDIUM** | Synthetic data only contained 20 customers and 4 plants instead of 34 customers and 11 plants. | **RESOLVED** | Regenerated dataset to feature exactly 34 verified customer names and 11 plant-name variations. |
| **DEF-10** | Data Model | **LOW** | Outdated comment in `02_MilestoneMeasures.dax` claiming delivery tracked via `Consignment_Status = "Delivered"`. | **RESOLVED** | Corrected comment to reflect that physical delivery date is an open missing data requirement. |
| **DEF-11** | Governance | **HIGH** | Blanket claims that tests passed before empirical execution. | **RESOLVED** | Segregated executed automated tests from unexecuted/blocked live environment checks. |
| **DEF-12** | DAX / Source | **CRITICAL** | ATD departure compliance measures existed despite ATD not being established in verified source data. | **RESOLVED** | Deleted all ATD-dependent measures from DAX library; removed `ATD_Actual_Date` from fact table and synthetic schema. |
| **DEF-13** | Source Contract | **HIGH** | `ETA_Baseline_Date` / `ETD_Baseline_Date` falsely claimed existence of separate baseline dates. | **RESOLVED** | Renamed to `ETA_Date` and `ETD_Date` across all M queries, DAX measures, and schemas. |
| **DEF-14** | Synthetic Data | **MEDIUM** | Synthetic `Shipment_Status` cardinality was 1,100 instead of matching source (~792). | **RESOLVED** | Aligned generator to produce exactly 792 distinct operational narrative strings. |

---

### Detailed Analyses of Phase 2.1 Reconciled Defects

#### DEF-12: Unverified ATD Departure Measures (CRITICAL)
- **Root Cause**: Earlier iterations assumed that vessel/flight departure (`ATD`) existed as a distinct timestamp in the source dataset. Forensic re-audit proved that source dates capture factory exit (`Factory_Dispatch_Date`) and terminal gate-in (`Terminal_Handover_Date`), but no actual sailing/flight timestamp.
- **Impact**: Calculating `[On-Time Departure Rate %]` and `[Avg Departure Variance]` constituted fabricated KPIs based on unsupported timestamps.
- **Resolution**: Completely purged all ATD measures from `DAX/01_BaseMeasures.dax`, `DAX/02_MilestoneMeasures.dax`, and `DAX/03_PerformanceMeasures.dax`. Replaced with a transparent gap audit measure `[Shipments Missing Actual Departure Date]` (100% gap).

#### DEF-13: False "Baseline" Date Nomenclature (HIGH)
- **Root Cause**: Naming the source ETA field `ETA_Baseline_Date` falsely implied that the source tracked both baseline and revised dates.
- **Impact**: Conceptual confusion regarding contract veracity.
- **Resolution**: Renamed `ETA_Baseline_Date` $\rightarrow$ `ETA_Date` and `ETD_Baseline_Date` $\rightarrow$ `ETD_Date` across all `.pq`, `.dax`, `.csv`, `.py`, and `.md` files.

#### DEF-14: Shipment Status Cardinality Drift (MEDIUM)
- **Root Cause**: Combinatorial text generation produced 1,100 variations instead of ~792.
- **Resolution**: Constrained generator to exactly 792 distinct narrative descriptions.
