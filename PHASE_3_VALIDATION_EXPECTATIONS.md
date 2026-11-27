# Phase 3 — Validation Expectations (Raw Data Model)
## Group Export – Logistics Control Tower

> [!NOTE]
> Derived from Python assertions on `SampleData/sample_shipment_tracking_synthetic.csv` (seed 42). Not yet executed inside Power BI Desktop.

| Measure / Table | Expected Value | Purpose |
| :--- | :---: | :--- |
| `fct_ShipmentTracking` rows | **4,035** | Confirms full row ingestion. |
| `[Total Shipments]` | **4,035** | Base row count. |
| `[Total Gross Weight (MT)]` | **40,115.2** | Sum of non-null `Gross_Weight_KG / 1000`. |
| `[Shipments with Recorded Gross Weight]` | **3,963** | Excludes 72 null weights from average denominator. |
| `[Average Weight per Shipment (MT)]` | **10.12** | `40,115.2 / 3,963`. |
| `[Consignment Status: On Time]` / `Delayed` / `Unclassified` | **3,698** / **276** / **61** | Raw source field distribution. |
| `[Performance Field: Passed]` / `Pending` / `Failed` / `Unclassified` | **2,011** / **1,284** / **414** / **326** | Raw source field distribution. |
| `[Sea]` + `[Air]` + `[Courier]` + `[Sea + Air]` | **2,739 + 813 + 322 + 161 = 4,035** | 100% modal coverage. |
