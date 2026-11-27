# Milestone Logic & State Engine Technical Audit (Phase 2)
## Group Export – Logistics Control Tower

### 1. Executive Summary & Audit Mandate
A comprehensive technical audit of the milestone progression engine, stage gate applicability rules, and cycle-time calculation logic was conducted by the Principal Power BI Solution Architect & Senior Data Quality Auditor.

#### Fundamental Guardrails Enforced
1. **Timestamp Veracity**: A milestone is recognized as reached **if and only if** a valid physical calendar date is recorded.
2. **Zero Date Inference**:
   - **Departure is never inferred from handover.** Handover to carrier/terminal does not confirm departure.
   - **Arrival is never inferred from ETA.** ETA is an operational estimate, not a verified event.
   - **No fabricated delivery dates.** The physical delivery milestone is explicitly treated as an uncaptured requirement.
3. **Mode-Specific Applicability**: Milestones that are non-applicable to a modality (e.g. Courier shipments skipping Port Carting and Terminal Handover) are not treated as missing data or operational bottlenecks.

---

### 2. Comprehensive Milestone Specification Matrix

| Stage | Milestone Name | Original Source Field | Business Meaning | Verified in Source? | Applicable Modes | Operational Gate Status | Sequential? | Legitimately Skippable? |
| :---: | :--- | :--- | :--- | :---: | :--- | :---: | :---: | :---: |
| **M1** | **Packing Completed** | `Packing Date` | Cargo packed, weighed, and verified in factory bay. | **Yes** | Air, Sea, Courier, Sea + Air | **Mandatory** | Yes (Origin) | No |
| **M2** | **Factory Dispatch** | `Dispatch Date` | Consignment exited manufacturing plant gate. | **Yes** | Air, Sea, Courier, Sea + Air | **Mandatory** | Yes (Origin) | No |
| **M3** | **Carting / Port In** | `Carting Date` / `Port Gate In` | Container/truck gated into seaport terminal or airport cargo complex. | **Yes** | Air, Sea, Sea + Air | **Mandatory for Freight** | Yes (Gateway) | **Yes (N/A for Courier)** |
| **M4** | **Customs Examination**| `Customs Exam` | Physical inspection of cargo by customs authorities. | **Yes** | Air, Sea, Sea + Air | **Conditional** | Intermediary | **Yes (Only if selected)** |
| **M5** | **LEO Clearance** | `LEO Date` | Let Export Order issued by customs. | **Yes** | Air, Sea, Courier, Sea + Air | **Mandatory** | Yes (Customs) | No |
| **M6** | **BL / AWB Release** | `BL Date` / `AWB Date` | Original transport title document issued by carrier. | **Yes** | Air, Sea, Courier, Sea + Air | **Mandatory** | Post-Clearance | No |
| **M7** | **Terminal Handover** | `Handover Date` | Cargo released into carrier custody at terminal. | **Yes** | Air, Sea, Sea + Air | **Mandatory for Freight** | Pre-Departure | **Yes (N/A for Courier)** |
| **M8** | **Departure (ATD)** | `ATD` | Vessel sailed or aircraft departed origin gateway. | **Yes** | Air, Sea, Courier, Sea + Air | **Mandatory** | Yes (Transit) | No |
| **M9** | **Physical Arrival (ATA)**| **None (Missing)** | Vessel berthed or cargo delivered at destination. | **NO (MISSING)** | Air, Sea, Courier, Sea + Air | **UNRESOLVED / BLOCKED** | Final Gate | **Cannot be evaluated** |

---

### 3. Modality-Specific Pipeline Behavior

#### 3.1. Maritime Freight (`Sea`)
- Follows the complete 8-stage verified lifecycle: $M1 \rightarrow M2 \rightarrow M3 \rightarrow [M4] \rightarrow M5 \rightarrow M6 \rightarrow M7 \rightarrow M8$.
- Port Carting ($M3$) and Terminal Handover ($M7$) are mandatory gates before vessel departure ($M8$).
- Dwell calculations strictly evaluate elapsed time between recorded timestamps ($M3 \rightarrow M5$ for customs, $M3 \rightarrow M8$ for pre-sailing port dwell).

#### 3.2. Air Cargo (`Air`)
- Follows the same core sequence, with $M3$ representing airport cargo terminal gate-in and $M7$ representing ground handler handover.
- Customs physical examination ($M4$) occurs only on flagged airway bills.

#### 3.3. Express Courier (`Courier`)
- Integrated door-to-door couriers (DHL Express, FedEx, UPS) operate under consolidated manifests.
- Seaport carting ($M3$) and terminal handover ($M7$) are **legitimately absent** ($null$).
- In `fct_ShipmentTracking.pq`, Courier consignments transition directly from Factory Dispatch ($M2$) / Handover to Transit Departure ($M8$).
- The data quality and milestone progression engines do NOT penalize Courier records for null carting dates.

#### 3.4. Multimodal Transit (`Sea + Air`)
- Origin sea leg follows $M1 \rightarrow M8$; transshipment and final delivery gates are pending external multimodal tracking integration.

---

### 4. Edge Case Ingestion & Robustness Audit

| Edge Case Scenario | Test Condition | Engineered Power Query / DAX Handling | Audit Verdict |
| :--- | :--- | :--- | :---: |
| **Missing Timestamps** | Intermediate milestone date is blank or null. | Milestone count measure evaluates strictly `NOT(ISBLANK())`. Dwell calculations require both start and end timestamps; nulls are excluded from `AVERAGEX`. | **PASS** |
| **Epoch & Placeholder Dates** | Date field contains `"1900-01-01"`, `"1970-01-01"`, `"2099-12-31"`. | `fnSafeDate` sanitizes out-of-bounds dates to `null`. Prevents false milestone completion and distorted durations. | **PASS** |
| **Text Strings in Date Fields** | Date field contains `"TBA"`, `"N/A"`, `"PENDING"`. | `fnSafeDate` traps invalid text strings and returns `null` cleanly without failing the query refresh. | **PASS** |
| **Out-of-Order Dates** | $M2 < M1$ (Dispatch earlier than Packing) or $M8 < M5$ (Departure earlier than LEO). | Dwell measures enforce `EndDate >= StartDate` in `FILTER`. Anomalies are flagged by `[Chronological Inversion Count]`. | **PASS** |
| **Partially Completed Shipments** | Shipment in progress (e.g. M1 to M3 complete, M5 to M8 null). | `Last_Recorded_Milestone` evaluates to highest non-null gate (`"M3: Carting / Port In"`). Does not assume future gates. | **PASS** |

