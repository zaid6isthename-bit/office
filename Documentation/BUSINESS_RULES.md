# Business Rules & Calculation Specifications (Revised)
## Group Export – Logistics Control Tower

### 1. Mandatory Restrictions & Architectural Guardrails
1. **GPS & Telematics Prohibition**: Real-time vehicle telematics are not integrated into the tracking architecture. The solution **strictly forbids** calculating live GPS coordinates, simulated nautical miles remaining, animated road trajectories, or synthetic estimated arrival hours based on fictitious vehicle speed.
2. **Authoritative Timestamp Rule**: A milestone is recognized as completed **if and only if** a valid physical calendar date is recorded.
   - **Never infer departure from handover.** Handover to terminal/carrier does not confirm departure.
   - **Never infer actual arrival from ETA.** ETA is an estimate.
   - **Never invent or assume an Actual Arrival Date (`ATA`).** The source data contains no verified actual arrival date field. Delivery confirmation is flagged as a **Missing Data Requirement**.
3. **No Unverified Assumptions**: All SLA thresholds, dwell tolerances, and grace periods must be treated as configurable parameters awaiting formal confirmation by business stakeholders.

---

### 2. Transport Modes & Load Type Separation
The actual source tracking system categorizes shipments into exactly four modalities:
- **`Air`**: Air freight cargo.
- **`Sea`**: Maritime containerized or conventional cargo.
- **`Courier`**: Express courier / small parcel consignments.
- **`Sea + Air`**: Multimodal combined sea and air transit.

> [!NOTE]
> **Load Type Distinction**: `FCL` (Full Container Load) and `LCL` (Less than Container Load) are containerization attributes stored in a dedicated `Container_Load_Type` field and are **not** transport modes.

---

### 3. Provisional 9-Stage Milestone Framework & Mode-Specific Applicability
The 9-stage sequence is maintained as a **provisional model** subject to operational review. Applicability varies by transport mode:

| Milestone Gate | Sea | Air | Courier | Sea + Air | Operational Trigger / Gate Rule |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **M1: Packing Completed** | Mandatory | Mandatory | Mandatory | Mandatory | Valid recorded packing completion date. |
| **M2: Factory Dispatch** | Mandatory | Mandatory | Mandatory | Mandatory | Valid recorded plant exit date. |
| **M3: Carting / Port In** | Mandatory | Mandatory | N/A | Mandatory | Gate-in at seaport terminal or airport cargo terminal. N/A for door-to-door courier. |
| **M4: Customs Examination**| Conditional | Conditional | N/A | Conditional | Applicable only if consignment is selected for physical inspection by customs. |
| **M5: LEO Clearance** | Mandatory | Mandatory | Integrated | Mandatory | Let Export Order issued by customs authorities. |
| **M6: BL / AWB Release** | Mandatory | Mandatory | Mandatory | Mandatory | Ocean Bill of Lading (Sea), Air Waybill (Air), Courier Waybill (Courier), or Multimodal BL. |
| **M7: Terminal Handover** | Mandatory | Mandatory | N/A | Mandatory | Handover to ocean carrier terminal or airline ground handling agent. |
| **M8: Vessel / Flight Departure** | Mandatory | Mandatory | Mandatory | Mandatory | Valid recorded actual departure date (`ATD`). |
| **M9: Port / Dest Arrival** | **Missing** | **Missing** | **Missing** | **Missing** | **MISSING IN SOURCE DATA.** Baseline `ETA` is recorded, but actual arrival (`ATA`) is not captured in the source. |

---

### 4. Status Architecture: Source-Reported vs. Independent Performance

To prevent ambiguity, the semantic model strictly decouples two distinct status concepts:

```
+-----------------------------------------------------------------------------------+
| 1. Source-Reported Consignment Status                                             |
|    - Extracted directly from operational tracking data ('Consignment Status')     |
|    - Examples: 'Delivered', 'In Transit', 'Customs Clearance', 'On Hold'          |
|    - Subject to operational reporting delays and manual updates                   |
+-----------------------------------------------------------------------------------+
                                        vs.
+-----------------------------------------------------------------------------------+
| 2. Independently Calculated Performance Status                                    |
|    - Calculated dynamically via DAX based solely on verified timestamps & SLAs    |
|    - Requires formal business confirmation of SLA parameters (see Section 5)      |
|    - Evaluates Departure Performance, Stage Dwells, and Elapsed ETA Variance     |
+-----------------------------------------------------------------------------------+
```

---

### 5. Configurable Business-Rule Parameters (Awaiting Confirmation)

> [!WARNING]
> **No Unapproved Hardcoded SLAs**:
> The following parameters must NOT be hardcoded into the production model. They are established as configurable parameters awaiting formal sign-off from group export logistics leadership.

| Parameter Name | Description | Current Provisional Value | Status |
| :--- | :--- | :---: | :--- |
| `pArrivalGracePeriodDays` | Buffer days allowed past ETA before classifying active shipment as delayed | *Unassigned* | **Awaiting Business Confirmation** |
| `pFactoryDispatchSLADays` | Max elapsed days between Packing and Factory Dispatch | *Unassigned* | **Awaiting Business Confirmation** |
| `pCartingToLEOSLADays` | Max elapsed days between Port Carting and Customs LEO clearance | *Unassigned* | **Awaiting Business Confirmation** |
| `pLEOToDepartureSLADays` | Max elapsed days between Customs LEO and Vessel/Flight departure | *Unassigned* | **Awaiting Business Confirmation** |
| `pCourierTransitSLADays` | Target lead time for international courier deliveries | *Unassigned* | **Awaiting Business Confirmation** |
| `pFiscalYearStartMonth` | First month of corporate financial calendar (e.g. 1 for Jan, 4 for Apr) | *Unassigned* | **Awaiting Business Confirmation** |

#### Provisional Independent Performance Evaluation (Subject to Parameter Confirmation)
When parameters are confirmed, a shipment's independent performance will be evaluated as follows:
- **Departure Performance**:
  $$\text{Departure Variance} = \text{ATD} - \text{ETD}$$
  - If $\text{ATD} \le \text{ETD} \rightarrow$ **On-Time Departure**.
  - If $\text{ATD} > \text{ETD} \rightarrow$ **Delayed Departure**.
- **Elapsed ETA Variance (Active In-Transit)**:
  - If $\text{Today} > \text{ETA} + \text{pArrivalGracePeriodDays} \rightarrow$ **ETA Exceeded / At Risk**.
  - If $\text{Today} \le \text{ETA} \rightarrow$ **Within ETA Schedule**.
- **Unclassified / Baseline Missing**:
  - If `ETD` or `ETA` is null, blank, or placeholder date $\rightarrow$ **Unclassified (Missing Baseline)**.

---

### 6. Cycle Time Durations (Elapsed Calendar Days)
Cycle times are computed **only** where both start and end timestamps are physically recorded and chronological integrity is satisfied ($\text{EndDate} \ge \text{StartDate}$):
1. **Factory Dispatch Lead Time**:
   $$\text{Days}_{\text{Factory Dwell}} = \text{Factory\_Dispatch\_Date} - \text{Packing\_Completed\_Date}$$
2. **Plant to Gateway Transit**:
   $$\text{Days}_{\text{Inland Transit}} = \text{Carting\_Port\_In\_Date} - \text{Factory\_Dispatch\_Date}$$
3. **Customs Turnaround (LEO)**:
   $$\text{Days}_{\text{Customs Clearance}} = \text{LEO\_Date} - \text{Carting\_Port\_In\_Date}$$
4. **Port / Terminal Dwell**:
   $$\text{Days}_{\text{Pre-Departure Dwell}} = \text{ATD\_Actual\_Date} - \text{Carting\_Port\_In\_Date}$$
5. **International Voyage Duration**:
   *Blocked / Not computable* due to absence of verified actual arrival date (`ATA`).
