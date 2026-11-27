# Phase 3 — Validation Expectations (Raw Data Model)
## Group Export – Logistics Control Tower

> [!NOTE]
> Derived from Python assertions on `SampleData/sample_shipment_tracking_synthetic.csv` (seed 42). Not yet executed inside Power BI Desktop.

| Measure / Table | Expected Value | Purpose |
| :--- | :---: | :--- |
| `fct_ShipmentTracking` rows | **4,035** | Confirms full row ingestion. |
| `[Total Shipments]` | **4,035** | Base row count. |
| `[Consignment Status: On Time]` / `Delayed` / `Unclassified` | **3,698** / **276** / **61** | Raw source field distribution. |
| `[Performance Field: Passed]` / `Pending` / `Failed` / `Unclassified` | **2,011** / **1,284** / **414** / **326** | Raw source field distribution. |
| `[Missing Gross Weight Count]` | **72** | Confirms nulls are preserved (not coerced to `0`). |
| `[Shipments with Recorded Gross Weight]` | **3,963** | `4,035 - 72 = 3,963`. |
| `[Missing ETD Count]` / `[Missing ETA Count]` | **61** / **61** | Confirms blank date handling. |
| `[Shipments Missing Actual Departure Date]` | **4,035** (100%) | Confirms zero fabricated ATD. |
| `[Shipments Missing Confirmed Arrival Date]` | **4,035** (100%) | Confirms zero fabricated ATA. |
| `[Sea]` + `[Air]` + `[Courier]` + `[Sea + Air]` | **2,739 + 813 + 322 + 161 = 4,035** | 100% modal coverage. |
