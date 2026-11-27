# Phase 3 — Report Build Guide (4 Pages)
## Group Export – Logistics Control Tower

> [!WARNING]
> **Mandatory Design Guardrails**:
> - **No fabricated map routes, GPS coordinates, or live tracking animations.**
> - **No ATD (actual departure) or ATA (actual arrival) KPIs.**
> - **Clearly label Source-Reported Status** (`Consignment_Status`, `Performance`) separately from **ETA-Based Operational Warnings** (`[Pending Shipments Past ETA]`).

---

## Page 1: Executive Overview
**Purpose**: High-level pipeline visibility, source-reported status breakdown, modal distribution, and data quality health.

| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **KPI Card 1** | Total Shipments | `[Total Shipments]` |
| **KPI Card 2** | Source Consignment On-Time % | `[Source Consignment On-Time %]` *(Subtitle: Source-Reported)* |
| **KPI Card 3** | Source Performance Pass Rate % | `[Performance Pass Rate %]` *(Subtitle: Source-Reported)* |
| **KPI Card 4** | Pending Shipments Past ETA | `[Pending Shipments Past ETA]` *(Subtitle: Schedule Warning Only)* |
| **KPI Card 5** | Documentation Completeness % | `[Overall Documentation Completeness %]` |
| **Stacked Column + Line** | Monthly Volume by Mode & Pending Overdue % | Axis: `dim_Date[Year_Month]`; Column: `[Total Shipments]`; Legend: `fct_ShipmentTracking[Transport_Mode]`; Line: `[% Pending Shipments Overdue ETA]` |
| **Donut / Bar Chart** | Transport Mode & Load Type Split | `fct_ShipmentTracking[Transport_Mode]`, `fct_ShipmentTracking[Container_Load_Type]`, `[Total Shipments]` |
| **Horizontal Bar Chart** | Top Plants by Shipment Volume | Axis: `dim_Plant[Plant_Code]` (or `Normalized_Plant_Group`); Value: `[Total Shipments]` |
| **Text / Alert Banner** | Data Reality Notice | Static text: *"Note: Source data lacks verified ATD and ATA timestamps. Consignment Status and Performance reflect source-reported values; Overdue ETA is an operational schedule warning."* |

---

## Page 2: Shipment Monitoring
**Purpose**: Searchable operational register for shipping coordinators.

| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **Slicers (Top Bar)** | Operational Filters | `dim_Plant[Plant_Code]`, `fct_ShipmentTracking[Transport_Mode]`, `fct_ShipmentTracking[Container_Load_Type]`, `fct_ShipmentTracking[Consignment_Status]`, `fct_ShipmentTracking[Performance]` |
| **Table Visual** | Shipment Monitoring Register | Columns: `Shipment_ID`, `Picklist_Number`, `Customer_Name`, `Plant_Code`, `Transport_Mode`, `Container_Load_Type`, `Freight_Forwarder`, `Carrier_Name`, `Container_Number`, `Vessel_Flight_Name`, `BL_AWB_Number`, `ETD_Date`, `ETA_Date`, `Last_Recorded_Milestone`, `Last_Milestone_Date`, `Consignment_Status`, `Performance`, `Shipment_Status` |

---

## Page 3: Export Milestones
**Purpose**: Milestone funnel progression (M1–M7) and verified origin-to-customs cycle times.

| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **Funnel / Clustered Bar** | Verified Milestone Gate Reach (M1–M7) | `[Milestone M1 Count (Packed)]`, `[Milestone M2 Count (Dispatched)]`, `[Milestone M3 Count (Carted / Port In)]`, `[Milestone M4 Count (Customs Exam)]`, `[Milestone M5 Count (LEO Cleared)]`, `[Milestone M6 Count (BL / AWB Released)]`, `[Milestone M7 Count (Handover Complete)]` |
| **KPI Card Trio** | Verified Cycle Times (Days) | `[Avg Factory Dispatch Lead Time (Days)]`, `[Avg Plant to Gateway Transit (Days)]`, `[Avg Customs Clearance Turnaround (Days)]`, `[Avg Documentation Release Lag (Days)]` |
| **Table Visual** | Mode-Specific Milestone Applicability | `dim_MilestoneStatus[Milestone_Name]`, `Applies_Sea`, `Applies_Air`, `Applies_Courier`, `Applies_Sea_Air`, `Source_Verification_Status` |

---

## Page 4: Performance Analytics
**Purpose**: Partner, customer, plant, and data quality analytics.

| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **Matrix / Table** | Customer Performance & Volume | Rows: `dim_Customer[Customer_Name]`; Values: `[Total Shipments]`, `[Total Gross Weight (MT)]`, `[Source Consignment On-Time %]`, `[Performance Pass Rate %]`, `[Pending Shipments Past ETA]` |
| **Matrix / Table** | Forwarder Performance | Rows: `dim_Forwarder[Freight_Forwarder]`; Values: `[Total Shipments]`, `[Avg Documentation Release Lag (Days)]`, `[Source Consignment On-Time %]`, `[Performance Pass Rate %]` |
| **Matrix / Table** | Carrier Analysis | Rows: `dim_Carrier[Carrier_Name]`; Values: `[Total Shipments]`, `[Total Gross Weight (MT)]`, `[Source Consignment On-Time %]`, `[Pending Shipments Past ETA]` |
| **Data Quality Cards** | Missing Data & Anomaly Audit | `[Missing Gross Weight Count]`, `[Missing ETD Count]`, `[Missing ETA Count]`, `[Missing BL / AWB Count]`, `[Chronological Inversion Count]`, `[Shipments Missing Actual Departure Date]`, `[Shipments Missing Confirmed Arrival Date]` |
