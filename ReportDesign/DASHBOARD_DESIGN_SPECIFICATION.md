# Dashboard Design Specification (Revised)
## Group Export – Logistics Control Tower

### 1. Canvas Architecture & Visual Hierarchy
- **Canvas Resolution**: 16:9 widescreen format (1920px $\times$ 1080px).
- **Grid Layout**: 8-point modular grid system with 16px margins and 12px gutters.
- **Theme**: `ControlTower_DarkNavy_Theme.json` (Deep Navy `#0A1128`, Container `#101F42`, Accent `#00D2FF`).
- **Data Reality Notice**: All operational views include a persistent data health indicator:
  `"Confirmed Physical Delivery (ATA) is not captured in source data. Delivery status reflects source Consignment Status."`

---

### 2. Multi-Page Structure & Functional Specifications

#### Page 1: Executive Overview (`/pages/ExecutiveOverview`)
- **Key Business Inquiries**: What is our total export volume? What is our departure on-time performance? How are modes (Air, Sea, Courier, Sea + Air) and container load types (FCL vs LCL) distributed?
- **Layout Architecture**:
  - **Top Banner (80px)**: Global Title, Refresh Timestamp, Global Slicers (`Fiscal Year`, `Origin Plant`, `Transport Mode`: `Air`, `Sea`, `Courier`, `Sea + Air`, `Load Type`: `FCL`, `LCL`).
  - **KPI Ribbon (120px, 6 Modular Cards)**:
    - Card 1: `Total Shipments`
    - Card 2: `Source-Reported Delivered` (from `Consignment_Status = "Delivered"`)
    - Card 3: `Active Pipeline` (Operational in-progress)
    - Card 4: `On-Time Departure Rate %` (Verified `ATD` $\le$ `ETD`)
    - Card 5: `Active Shipments Past ETA` (Flagging schedule overrun)
    - Card 6: `Missing Delivery Confirmation %` (100% missing in source)
  - **Middle Row (460px)**:
    - Left (60%): **Shipment Volume Trend by Mode** (Stacked Column showing monthly volumes by `Sea`, `Air`, `Courier`, `Sea + Air` with Departure On-Time % overlay).
    - Right (40%): **Plant-to-Market Trade Lane Matrix** (Origin Plant volume vs Destination Region).
  - **Bottom Row (380px)**:
    - Left (50%): **Departure Variance by Carrier & Mode** (Ranking partners by average departure delay days).
    - Right (50%): **Data Quality & Baseline Completeness** (Tracking missing ETD, missing ETA, and unassigned fields).

---

#### Page 2: Operational Shipment Monitoring Register (`/pages/ShipmentMonitoring`)
- **Target Audience**: Export Coordinators, Freight Desks, Plant Shipping Clerks.
- **Search & Filter Bar (100px)**:
  - Search input: matches `Shipment ID`, `Picklist No`, `Container No`, or `BL/AWB`.
  - Dropdowns: Mode (`Air`, `Sea`, `Courier`, `Sea + Air`), Load Type (`FCL`, `LCL`), Consignment Status.
- **Data Grid (880px)**:
  - Column 1: `Source Consignment Status` (Badge: Delivered, In Transit, Customs Hold, etc.)
  - Column 2: `Shipment ID`
  - Column 3: `Picklist No`
  - Column 4: `Customer Name`
  - Column 5: `Plant Code`
  - Column 6: `Transport Mode` (`Air`, `Sea`, `Courier`, `Sea + Air`)
  - Column 7: `Load Type` (`FCL`, `LCL`, `N/A`)
  - Column 8: `Carrier / Forwarder / Courier`
  - Column 9: `Container No / Equipment`
  - Column 10: `BL / AWB / Waybill No`
  - Column 11: `ETD Date`
  - Column 12: `ATD Date`
  - Column 13: `Departure Variance (Days)` (Calculated `ATD - ETD`)
  - Column 14: `ETA Date` (Baseline estimated arrival)
  - Column 15: `Last Recorded Milestone` (Highest verified gate)
  - Column 16: `Last Milestone Date`

---

#### Page 3: Export Milestone Progression Funnel (Provisional) (`/pages/MilestoneFunnel`)
- **Top Section (350px)**: Mode-filtered pipeline funnel showing volume at verified stages (M1 through M8).
- **Bottom Section (600px)**:
  - Card 1: `Avg Factory Dispatch Lead Time` (Packing to Dispatch).
  - Card 2: `Avg Plant to Gateway Transit` (Dispatch to Carting).
  - Card 3: `Avg Customs Turnaround` (Carting to LEO).
  - Card 4: `Avg Pre-Departure Port Dwell` (Carting to Departure).
  - **Notice Box**: Explains that international voyage duration and final arrival dwell are omitted pending integration of actual arrival timestamps (`ATA`).

---

#### Page 4: Carrier, Forwarder & Partner Analytics (`/pages/PerformanceAnalytics`)
- **Scorecards**:
  - Carrier Departure Adherence: Total Departures | On-Time Departure % | Avg Departure Delay Days.
  - Forwarder Documentation Turnaround: Avg days from LEO clearance to BL/AWB documentation release.
  - Plant Dispatch Efficiency: Packing to Dispatch lead times across Plant-01 through Plant-04.
