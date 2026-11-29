# Phase 3 — Power BI Desktop Implementation Guide
## Group Export – Logistics Control Tower

> [!IMPORTANT]
> **Implementation Scope & Execution Status**:
> This guide provides the complete, step-by-step offline implementation package for **Microsoft Power BI Desktop** using the verified synthetic dataset (`SampleData/sample_shipment_tracking_synthetic.csv`).
> **Do NOT connect to corporate SharePoint or use real company data during this phase.** Power BI Desktop execution has not been run in this headless environment and must be executed manually following these steps.

---

## 1. Pre-Implementation Review Findings & Decisions

Before loading into Power BI Desktop, the following technical points were audited and resolved:

1. **Missing Gross Weight Null Preservation (`fct_ShipmentTracking.pq`)**:
   - **Fix Applied**: Removed silent coercion of blank/null `Gross_Weight_KG`, `Net_Weight_KG`, `CBM_Volume`, and `Total_Packages` to `0.0`. Nulls are now strictly preserved.
   - **DAX Alignment**: Added `[Shipments with Recorded Gross Weight]` to `01_BaseMeasures.dax` so `[Average Weight per Shipment (MT)]` divides only by shipments with recorded weight. Added `[Missing Gross Weight Count]` and `[% Missing Gross Weight]` to `04_DataQualityMeasures.dax`.
2. **Customer Code vs. Customer Name Decision (`dim_Customer.pq`)**:
   - **Audit Finding**: Earlier workbook inspection identified a `Customer Code` field, but the full 107-column source workbook/inventory is **not present in this workspace**. Therefore, `Customer_Code` completeness, uniqueness, and relationship to `Customer_Name` are **UNVERIFIED / BLOCKED** from automated inspection here.
   - **Offline Decision**: `Customer_Name` (trimmed, 34 distinct entities) with deterministic `Customer_Key` remains the chosen key for the offline synthetic model. Do not invent a `Customer_Code` mapping.
   - **Required Pre-Production Check**: Before production cutover, inspect the actual 107-column workbook/SharePoint list for `Customer Code`: (a) % non-blank, (b) whether 1 `Customer Code` maps to 1 `Customer Name` or unifies spelling variants, and (c) whether multiple codes map to 1 name. If complete and stable, promote `Customer Code` to the natural key of `dim_Customer`.
   - **Critical M Bug Fixed**: Fixed a defect in `dim_Customer.pq` where `CombinedWithDefault` previously referenced `DistinctCustomers` instead of `AddCustomerKey`, which would have yielded null `Customer_Key` values for all 34 customers.
3. **Plant-Name Variations & Controlled Normalization (`dim_Plant.pq`)**:
   - **Decision**: Preserves all **11 source plant-name variations** as the primary key `Plant_Code` so distinct plants are never irreversibly merged without business evidence. Added `Normalized_Plant_Group` and `Mapping_Status` (`"Provisional Grouping (Awaiting Sign-Off)"`) for optional executive rollups.
4. **Zero Unsupported Departure/Arrival Metrics**:
   - Confirmed zero references to `ATD_Actual_Date`, `ATA_Actual_Date`, `POD`, or unsupported delivery/departure KPIs remain in any `.pq` or `.dax` file.

---

## 2. Step-by-Step Power BI Desktop Setup

### Step 2.1: Initialize PBIP Project Scaffold
1. Open **Power BI Desktop** (November 2024 or later).
2. Enable Preview Features (**File > Options and settings > Options > Preview features**):
   - `Power BI Project (.pbip) save option`
   - `Store semantic model using TMDL format`
   - `Power BI Enhanced Report Format (PBIR)`
3. Restart Power BI Desktop if prompted.
4. Save a blank report as:
   `GroupExport_ControlTower.pbip` inside the workspace root folder.

### Step 2.2: Configure Power Query Parameters
Open **Transform Data** (Power Query Editor), click **Manage Parameters > New Parameter**, and create these 5 parameters in exact order:

| Parameter Name | Type | Current Value (Offline Dev) | Notes |
| :--- | :---: | :--- | :--- |
| `pSharePointSiteURL` | Text | `https://placeholder.sharepoint.com/sites/Exports` | Dummy placeholder; unused when `pOfflineMode = true`. |
| `pSharePointListName` | Text | `Group Export Shipment Tracking` | Target SharePoint list title. |
| `pOfflineMode` | Logical | `TRUE` | **Must be `TRUE`** for offline synthetic implementation. |
| `pFallbackCsvPath` | Text | `<YOUR_WORKSPACE_PATH>\SampleData\sample_shipment_tracking_synthetic.csv` | **Important**: Power BI Desktop `File.Contents()` requires an absolute local path. Replace `<YOUR_WORKSPACE_PATH>` with your local clone path (e.g. `C:\Users\<User>\Downloads\GroupExport_ControlTower`). |
| `pFiscalYearStartMonth` | Decimal Number | `1` | Configurable fiscal start month (`1` = Jan). Awaiting Finance confirmation. |

---

## 3. Exact Query Creation Order, Dependencies & Load Settings

Create queries in Power Query Editor (**New Source > Blank Query > Advanced Editor**) in the exact dependency order below:

| Order | Query Name | Source File | Upstream Dependencies | Enable Load? |
| :---: | :--- | :--- | :--- | :---: |
| **1** | `fnGetSharePointList` | [`PowerQuery/fnGetSharePointList.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/fnGetSharePointList.pq) | Parameters (`pSharePointSiteURL`, `pSharePointListName`, `pOfflineMode`, `pFallbackCsvPath`) | **N/A (Function)** |
| **2** | `fct_ShipmentTracking` | [`PowerQuery/fct_ShipmentTracking.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/fct_ShipmentTracking.pq) | `fnGetSharePointList` | **Yes (Checked)** |
| **3** | `dim_Date` | [`PowerQuery/dim_Date.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_Date.pq) | `pFiscalYearStartMonth` | **Yes (Checked)** |
| **4** | `dim_Customer` | [`PowerQuery/dim_Customer.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_Customer.pq) | `fct_ShipmentTracking` | **Yes (Checked)** |
| **5** | `dim_Plant` | [`PowerQuery/dim_Plant.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_Plant.pq) | `fct_ShipmentTracking` | **Yes (Checked)** |
| **6** | `dim_CarrierForwarder` | [`PowerQuery/dim_CarrierForwarder.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_CarrierForwarder.pq) | `fct_ShipmentTracking` | **Yes (Checked)** |
| **7** | `dim_MilestoneStatus` | [`PowerQuery/dim_MilestoneStatus.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_MilestoneStatus.pq) | Static Reference Table | **Yes (Checked)** |

Click **Close & Apply** after creating all 7 queries.

---

## 4. Theme Import Instructions
1. In Power BI Desktop **Report View**, select the **View** ribbon.
2. Expand the **Themes** gallery dropdown and click **Browse for themes...**.
3. Select [`Themes/Legrand_Minimal_Theme.json`](file:///c:/Users/Zaid%20Mohammed/Downloads/GroupExport_ControlTower/Themes/Legrand_Minimal_Theme.json).
4. Confirm canvas background updates to `#F7F8FA` (Light Cool Grey), cards to `#FFFFFF` (White), and primary brand accents to `#E30613` (Legrand Red).
