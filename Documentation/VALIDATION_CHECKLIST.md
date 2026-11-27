# Enterprise BI Quality & Validation Checklist (Revised)
## Group Export – Logistics Control Tower

This checklist establishes verification gates across Data Engineering (M), Tabular Modeling (TMDL/DAX), Theme Validation, and Report UX.

> [!NOTE]
> Tests must not be marked as passed without recorded empirical execution against the target environment.

---

### Phase 1: Power Query M Ingestion & Schema Alignment
- [ ] **Transport Modes**: `Transport_Mode` is mapped strictly to `{"Air", "Sea", "Courier", "Sea + Air"}`.
- [ ] **Load Type Separation**: `Container_Load_Type` (`FCL`, `LCL`, `N/A`) is captured in a dedicated field, not combined with Mode.
- [ ] **No Fabricated Arrival Dates**: Verified that `ATA_Actual_Date` is not generated, simulated, or inferred in M scripts.
- [ ] **Source Consignment Status**: `Consignment_Status` is extracted as reported by operations and maintained as an independent column.
- [ ] **Configurable Fiscal Start**: Calendar script accepts `pFiscalYearStartMonth` as a configurable parameter without assuming April.
- [ ] **Date Parsing Resilience**: Epoch dates (`1900-01-01`), dummy dates (`2099-12-31`), and text placeholders (`"TBA"`, `"N/A"`) resolve to `null`.
- [ ] **SharePoint Parameterization**: SharePoint site URL and List name are parameterized (`pSharePointSiteURL`, `pSharePointListName`).
- [ ] **SharePoint Pagination Verification**: Ingestion script tested against live SharePoint tenant for pagination beyond the 5,000-item threshold (Status: **Pending Live Access**).

---

### Phase 2: Tabular Semantic Model & Star Schema Validation
- [ ] **Star Schema Relationships**: All relationships are 1-to-many, single-direction from dimension to fact.
- [ ] **Role-Playing Date Links**: `dim_Date[Date]` linked to `fct_ShipmentTracking[ETD_Baseline_Date]` (Active), and `Factory_Dispatch_Date` (Inactive via `USERELATIONSHIP`).
- [ ] **Removal of Inactive Arrival Links**: Inactive relationship to `ATA_Actual_Date` removed from the model specification.
- [ ] **Mode-Specific Milestone Logic**: `dim_MilestoneStatus` reflects applicability across `Air`, `Sea`, `Courier`, and `Sea + Air`.

---

### Phase 3: DAX Code Quality & Measure Governance
- [ ] **Decoupled Measures Table**: All measures reside in `_Measures` organized inside clean display folders.
- [ ] **No References to Fabricated ATA**: All DAX measures audited to ensure zero references to `ATA_Actual_Date`.
- [ ] **Separation of Statuses**: Measures clearly distinguish between source-reported consignment status and calculated departure/milestone metrics.
- [ ] **Zero Division Guard**: All divisions use `DIVIDE(numerator, denominator, 0)`.
- [ ] **Configurable SLA Integration**: Milestone and delay measures reference configurable parameter logic rather than hardcoded 1-day, 3-day, or 5-day thresholds.

---

### Phase 4: Theme, UI/UX & Visual Standards
- [ ] **Theme Schema Validity**: `Themes/ControlTower_DarkNavy_Theme.json` validates against the Power BI theme JSON schema.
- [ ] **Visual Differentiation**: Visuals display source-reported status distinctly from independently calculated performance metrics.
- [ ] **Delivery Data Missing Banner**: Visual specifications include an explicit banner or indicator informing users that confirmed delivery dates are pending source integration.

---

### Phase 5: Verification Sign-Off Status
| Validation Gate | Target Environment | Executed By | Execution Date | Audit Status |
| :--- | :--- | :--- | :--- | :--- |
| M Syntax & Logic Audit | Local Development | Senior BI Architect | 2026-11-11 | Audited & Corrected |
| DAX Pattern Audit | Local Development | Enterprise BI Dev | 2026-11-11 | Audited & Corrected |
| Synthetic Dataset Load | Local Python Generator | Data Engineer | 2026-11-11 | Executed & Verified |
| SharePoint Live Connect | Tenant Production List | Cloud Data Engineer | Unscheduled | **BLOCKED (Missing Tenant URL & Credentials)** |
| SLA Business Sign-off | Stakeholder Review | Logistics Leadership | Unscheduled | **PENDING (Awaiting Business Rules Approval)** |
