# Project Architecture & Technical Topology (Revised)
## Group Export – Logistics Control Tower

### 1. High-Level Architectural Diagram

```mermaid
flowchart TD
    subgraph Data_Source ["Data Tier: Microsoft 365 SharePoint Online / Source Files"]
        SPList["SharePoint List: 'Group Export Shipment Tracking'<br/>(~107 source fields, ~4,035 records)<br/>Mode: Air, Sea, Courier, Sea + Air | Load Type: FCL/LCL"]
        SPAuth["Azure AD / Microsoft 365 OAuth 2.0 Auth"]
    end

    subgraph Data_Prep ["Data Engineering & Transformation (Power Query M Engine)"]
        Connector["fnGetSharePointList.pq<br/>(Parameterized Connector: API v2.0 / Implementation 2.0)<br/>*Pagination & 5k threshold subject to live testing*"]
        Staging["stg_ShipmentTracking<br/>(Column Mapping, Type Coercion, Null Sanitation)"]
        Normalize["Transformations & Deduplication<br/>(Mode Normalization, Separate Load Type, Safe Date Parsing)"]
        
        DimDate["dim_Date<br/>(Configurable Calendar)"]
        DimCust["dim_Customer<br/>(Customer Master)"]
        DimPlant["dim_Plant<br/>(Origin Facilities)"]
        DimLSP["dim_CarrierForwarder<br/>(LSP Master)"]
        DimMilestone["dim_MilestoneStatus<br/>(Provisional Stage Gates)"]
        FactShipment["fct_ShipmentTracking<br/>(Fact Table: Verified Dates & Source Consignment Status)"]
    end

    subgraph Semantic_Layer ["Tabular Semantic Model (TMDL / PBIP)"]
        Relationships["Star Schema Model<br/>(1-to-Many Single Direction Relationships)"]
        DAXCalculations["Enterprise DAX Measure Library<br/>(Volume, Departure SLA, Dwells, Missing ATA Flags, DQ Auditing)"]
        RLS["Row-Level Security (RLS)<br/>(Plant & Logistics Partner Partitions)"]
    end

    subgraph Presentation_Layer ["Presentation Tier (PBIR Enhanced Report Format)"]
        Theme["Enterprise Theme JSON<br/>(Dark Navy #0A1128, Cyan Accent, High Contrast)"]
        P1["Page 1: Executive Control Tower Overview"]
        P2["Page 2: Operational Shipment Monitoring Register"]
        P3["Page 3: Export Milestone Progression Funnel (Provisional)"]
        P4["Page 4: Carrier, Forwarder & Plant Performance Analytics"]
    end

    SPList -->|OData / REST| Connector
    SPAuth -.->|Token Validation| Connector
    Connector --> Staging
    Staging --> Normalize
    Normalize --> FactShipment
    Normalize --> DimCust
    Normalize --> DimPlant
    Normalize --> DimLSP
    DimDate -.->|Generated M Script| Relationships
    DimCust --> Relationships
    DimPlant --> Relationships
    DimLSP --> Relationships
    DimMilestone --> Relationships
    FactShipment --> Relationships

    Relationships --> DAXCalculations
    DAXCalculations --> RLS
    RLS --> Theme
    Theme --> P1
    Theme --> P2
    Theme --> P3
    Theme --> P4
```

---

### 2. Ingestion & Connectivity Strategy
- **SharePoint Connector Parameterization**: We utilize `fnGetSharePointList.pq` with parameterized site URL and list name.
- **SharePoint Threshold & Pagination Notice**:
  > [!IMPORTANT]
  > While `Implementation="2.0"` in Power Query utilizes the modern OData API, **we do NOT make unverified claims that the connector automatically bypasses SharePoint thresholds without testing**. Live pagination, batch retrieval sizes, and threshold handling must be validated directly against the tenant's list view configuration during pilot testing.
- **Source Display Headers vs. Internal Schema**:
  - The ingestion code maps verified source display headers.
  - SharePoint internal column names (`StaticName`) must be confirmed via a tenant schema export before production cutover.
- **Synthetic Test Data Isolation**:
  - A local parameter `pOfflineMode` allows development against synthetic datasets, guaranteeing that internal tenant credentials and business records are never exposed.

---

### 3. Star Schema Data Model Architecture
- **Fact Table**:
  - `fct_ShipmentTracking`: Grain = 1 row per unique Shipment ID (`Shipment_ID`). Contains logistics identifiers (BL, AWB, Container), volumetrics, verified milestone dates (M1 through M8), and source-reported `Consignment_Status`.
  - **Notice regarding Delivery**: Because actual arrival date (`ATA`) is not present in the source workbook, `ATA_Actual_Date` is omitted. Delivery confirmation is treated as a missing data requirement.
- **Dimension Tables**:
  - `dim_Date`: Configurable calendar dimension linked to `ETD_Baseline_Date` (Active) and `Factory_Dispatch_Date` (Inactive via `USERELATIONSHIP`).
  - `dim_Customer`: Unique customer entities, destination countries, and trade corridors.
  - `dim_Plant`: Origin plants, dispatch hubs, and default exit gateways.
  - `dim_CarrierForwarder`: Logistics partners (Freight Forwarders, Ocean Carriers, Airlines, Courier Services).
  - `dim_MilestoneStatus`: Master reference of the provisional 9 export milestone gates and mode-specific applicability flags.

---

### 4. Semantic Layer & PBIP Governance
- **TMDL (Tabular Model Definition Language)**: Source-controllable text definitions for tables, relationships, and measures.
- **PBIR (Power BI Enhanced Report Format)**: Declarative JSON visual and page definitions.
- **Measure Grouping**: All DAX measures reside in `_Measures` organized into display folders. Unconfirmed SLAs are modeled with configurable parameters or clearly tagged as provisional.
