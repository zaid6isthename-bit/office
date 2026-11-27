# Syntax & Schema Validation Checks (Revised)
## Group Export – Logistics Control Tower

### 1. Executed Unit & Schema Tests

| Target Component | File Path | Test Description | Execution Command / Method | Execution Result |
| :--- | :--- | :--- | :--- | :---: |
| **Theme JSON Schema** | `Themes/ControlTower_DarkNavy_Theme.json` | Syntax parse, hex color validity, text classes | Python `json.load()` | **PASSED** |
| **Synthetic Dataset Schema** | `SampleData/sample_shipment_tracking_synthetic.csv` | Header count, row count, mode values, load types, verify no ATA column | Python CSV audit | **PASSED** (4,035 rows, modes: Air, Sea, Courier, Sea + Air; Load types: FCL, LCL, N/A; ATA absent) |
| **Power Query M Static Audit** | `PowerQuery/*.pq` | Audit for removed ATA references, mode mappings, load type extraction, safe date logic | Code inspection & syntax review | **AUDITED & ALIGNED** |
| **DAX Measures Static Audit** | `DAX/*.dax` | Audit for removal of ATA references, unapproved SLAs, and separation of source status | Code inspection & syntax review | **AUDITED & ALIGNED** |

---

### 2. Tests Awaiting Live Execution (Unexecuted / Blocked)

| Target Component | Dependency / Blocker | Current Status |
| :--- | :--- | :--- |
| **SharePoint API Retrieval** | Missing SharePoint Online Site URL, tenant authentication credentials, and List GUID | **NOT EXECUTED (Blocked)** |
| **SharePoint 5,000-Item Pagination** | Requires live execution against production SharePoint tenant list | **NOT EXECUTED (Blocked)** |
| **VertiPaq Engine In-Memory Load** | Requires saving `.pbip` scaffold in Power BI Desktop and executing `Close & Apply` | **PENDING USER STEP** |
| **SLA Threshold Verification** | Requires formal review and sign-off by logistics stakeholders | **PENDING BUSINESS CONFIRMATION** |
