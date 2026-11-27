# Phase 3 — Report Build Guide (Raw Data Analysis Only)
## Group Export – Logistics Control Tower

> [!WARNING]
> **Mandatory Scope & Design Guardrails**:
> - **Raw data and descriptive analysis only.** Zero departmental, forwarder, carrier, or plant performance evaluations/scorecards.
> - **No fabricated map routes, GPS coordinates, ATD, or ATA.**

---

## Page 1: Executive Overview (Raw Volume & Distribution)
| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **KPI Card 1** | Total Shipments | `[Total Shipments]` |
| **KPI Card 2** | Total Gross Weight (MT) | `[Total Gross Weight (MT)]` |
| **KPI Card 3** | Total Volume (CBM) | `[Total Volume (CBM)]` |
| **KPI Card 4** | Distinct Customers | `[Distinct Customers]` |
| **KPI Card 5** | Doc Completeness % | `[Overall Documentation Completeness %]` |
| **Stacked Column** | Monthly Shipment Volume by Mode | Axis: `dim_Date[Year_Month]`; Values: `[Total Shipments]`; Legend: `dim_TransportMode[Transport_Mode]` |
| **Bar / Donut** | Transport Mode & Load Type Breakdown | `dim_TransportMode[Transport_Mode]`, `fct_ShipmentTracking[Container_Load_Type]`, `[Total Shipments]` |
| **Horizontal Bar** | Volume by Plant | Axis: `dim_Plant[Plant_Display_Name]`; Value: `[Total Shipments]` |

---

## Page 2: Shipment Monitoring (Raw Operational Register)
| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **Slicers** | Raw Attribute Filters | `dim_Plant[Plant_Display_Name]`, `dim_TransportMode[Transport_Mode]`, `fct_ShipmentTracking[Container_Load_Type]`, `fct_ShipmentTracking[Consignment_Status]`, `fct_ShipmentTracking[Performance]` |
| **Table Visual** | Shipment Register | `Shipment_ID`, `Picklist_Number`, `Customer_Name`, `Plant_Code`, `Transport_Mode`, `Container_Load_Type`, `Freight_Forwarder`, `Carrier_Name`, `Container_Number`, `Vessel_Flight_Name`, `BL_AWB_Number`, `ETD_Date`, `ETA_Date`, `Last_Recorded_Milestone`, `Last_Milestone_Date`, `Consignment_Status`, `Performance`, `Shipment_Status` |

---

## Page 3: Export Milestones (Recorded Dates Analysis)
| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **Bar / Funnel** | Recorded Milestone Date Counts (M1–M7) | `[Milestone M1 Count (Packed)]` through `[Milestone M7 Count (Handover Complete)]` |
| **KPI Cards** | Raw Elapsed Days Between Recorded Dates | `[Avg Factory Dispatch Lead Time (Days)]`, `[Avg Plant to Gateway Transit (Days)]`, `[Avg Customs Clearance Turnaround (Days)]`, `[Avg Documentation Release Lag (Days)]` |
| **Table Visual** | Milestone Field Availability by Mode | `dim_MilestoneStatus[Milestone_Name]`, `Applies_Sea`, `Applies_Air`, `Applies_Courier`, `Applies_Sea_Air`, `Source_Verification_Status` |

---

## Page 4: Entity & Data Quality Breakdown
| Visual Type | Title | Verified Measures / Columns Used |
| :--- | :--- | :--- |
| **Table** | Volume & Weight by Customer | `dim_Customer[Customer_Name]`, `[Total Shipments]`, `[Total Gross Weight (MT)]`, `[Total Volume (CBM)]` |
| **Table** | Volume by Forwarder | `dim_Forwarder[Freight_Forwarder]`, `[Total Shipments]`, `[Total Gross Weight (MT)]` |
| **Table** | Volume by Carrier | `dim_Carrier[Carrier_Name]`, `[Total Shipments]`, `[Total Gross Weight (MT)]` |
| **KPI Cards** | Raw Data Quality & Missing Fields | `[Missing Gross Weight Count]`, `[Missing ETD Count]`, `[Missing ETA Count]`, `[Missing BL / AWB Count]`, `[Chronological Inversion Count]`, `[Shipments Missing Actual Departure Date]`, `[Shipments Missing Confirmed Arrival Date]` |
