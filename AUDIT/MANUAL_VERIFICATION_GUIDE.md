# Power BI Desktop Manual Verification Guide (Phase 2)
## Group Export – Logistics Control Tower

This guide provides step-by-step instructions for verifying the Group Export Logistics Control Tower development workspace inside Microsoft Power BI Desktop.

---

### Step 1: Power BI Desktop Environment Preparation
1. Launch **Power BI Desktop** (Version: November 2024 or later).
2. Go to **File > Options and settings > Options > Preview features**.
3. Verify that the following preview features are checked:
   - **Power BI Project (.pbip) save option**
   - **Store semantic model using TMDL format**
   - **Power BI Enhanced Report Format (PBIR)**
4. Restart Power BI Desktop if changes were made.
5. Create a new blank report and save it as:
   `c:\Users\Zaid Mohammed\Downloads\GroupExport_ControlTower\GroupExport_ControlTower.pbip`

---

### Step 2: Power Query Parameter Setup
1. In Power BI Desktop, click **Transform Data** on the Home ribbon to open the Power Query Editor.
2. In the **Home** ribbon of Power Query, click **Manage Parameters > New Parameter** and create the following five parameters:

| Parameter Name | Type | Current / Default Value | Purpose |
| :--- | :---: | :--- | :--- |
| `pSharePointSiteURL` | Text | `"https://tenant.sharepoint.com/sites/Exports"` | Placeholder tenant URL |
| `pSharePointListName`| Text | `"Group Export Shipment Tracking"` | Target list name |
| `pOfflineMode` | Logical | `TRUE` | Forces local offline synthetic load |
| `pFallbackCsvPath` | Text | `"SampleData/sample_shipment_tracking_synthetic.csv"` | Relative or absolute path to test fixture |
| `pFiscalYearStartMonth` | Decimal Number | `1` | Configurable fiscal year start month (1 = Jan) |

---

### Step 3: Importing Power Query M Scripts
Create seven blank queries in Power Query (**New Source > Blank Query > Advanced Editor**) and paste the contents of each `.pq` file:

1. **Connector Function**:
   - Query Name: `fnGetSharePointList`
   - Paste code from: [`PowerQuery/fnGetSharePointList.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/fnGetSharePointList.pq)
2. **Fact Table**:
   - Query Name: `fct_ShipmentTracking`
   - Paste code from: [`PowerQuery/fct_ShipmentTracking.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/fct_ShipmentTracking.pq)
3. **Date Dimension**:
   - Query Name: `dim_Date`
   - Paste code from: [`PowerQuery/dim_Date.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_Date.pq)
4. **Customer Dimension**:
   - Query Name: `dim_Customer`
   - Paste code from: [`PowerQuery/dim_Customer.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_Customer.pq)
5. **Plant Dimension**:
   - Query Name: `dim_Plant`
   - Paste code from: [`PowerQuery/dim_Plant.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_Plant.pq)
6. **Logistics Partner Dimension**:
   - Query Name: `dim_CarrierForwarder`
   - Paste code from: [`PowerQuery/dim_CarrierForwarder.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_CarrierForwarder.pq)
7. **Milestone Reference Dimension**:
   - Query Name: `dim_MilestoneStatus`
   - Paste code from: [`PowerQuery/dim_MilestoneStatus.pq`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/PowerQuery/dim_MilestoneStatus.pq)

*Verification Gate*: Click **Close & Apply**. Verify that 4,035 rows load into `fct_ShipmentTracking` without data type conversion errors or timeout warnings.

---

### Step 4: Establishing Data Model Relationships
In the **Model View** of Power BI Desktop, establish the following single-direction relationships:

1. `dim_Date[Date]` $\rightarrow$ `fct_ShipmentTracking[ETD_Baseline_Date]`
   - Cardinality: **1 to Many (1:*)** | Cross-filter: **Single** | State: **Active**
2. `dim_Date[Date]` $\rightarrow$ `fct_ShipmentTracking[Factory_Dispatch_Date]`
   - Cardinality: **1 to Many (1:*)** | Cross-filter: **Single** | State: **Inactive**
3. `dim_Customer[Customer_Key]` $\rightarrow$ `fct_ShipmentTracking[Customer_Key]`
   - Cardinality: **1 to Many (1:*)** | Cross-filter: **Single** | State: **Active**
4. `dim_Plant[Plant_Code]` $\rightarrow$ `fct_ShipmentTracking[Plant_Code]`
   - Cardinality: **1 to Many (1:*)** | Cross-filter: **Single** | State: **Active**
5. `dim_CarrierForwarder[Partner_Key]` $\rightarrow$ `fct_ShipmentTracking[Partner_Key]`
   - Cardinality: **1 to Many (1:*)** | Cross-filter: **Single** | State: **Active**

*Verification Gate*: Ensure zero Many-to-Many relationship warnings appear.

---

### Step 5: Applying Custom Theme
1. In Power BI Desktop, select the **View** ribbon.
2. In the **Themes** gallery, click the dropdown arrow and select **Browse for themes...**.
3. Choose [`Themes/ControlTower_DarkNavy_Theme.json`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/Themes/ControlTower_DarkNavy_Theme.json).
4. Verify that the canvas background updates to `#0A1128` (Deep Navy) and typography callouts update to `#00D2FF` (Cyan).

---

### Step 6: Creating the Decoupled Measure Table
1. On the **Home** ribbon, click **Enter Data**.
2. Name the table `_Measures` and click **Load**.
3. Create new measures in `_Measures` by copying expressions from:
   - [`DAX/01_BaseMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/01_BaseMeasures.dax)
   - [`DAX/02_MilestoneMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/02_MilestoneMeasures.dax)
   - [`DAX/03_PerformanceMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/03_PerformanceMeasures.dax)
   - [`DAX/04_DataQualityMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/04_DataQualityMeasures.dax)
4. Delete the default blank column `Column1` from `_Measures` so the table icon changes to the calculator measure icon.

---

### Step 7: Verifying KPI Cards & Visual Calculations
Create a test report page and place the following KPI cards:
- Card 1: `[Total Shipments]` $\rightarrow$ Expected value: **4,035**
- Card 2: `[Source Consignment On-Time]` $\rightarrow$ Expected value: **3,698**
- Card 3: `[Source Consignment Delayed]` $\rightarrow$ Expected value: **276**
- Card 4: `[Performance Passed]` $\rightarrow$ Expected value: **2,011**
- Card 5: `[Performance Pending]` $\rightarrow$ Expected value: **1,284**
- Card 6: `[Performance Failed]` $\rightarrow$ Expected value: **414**
- Card 7: `[Shipments Missing Confirmed Arrival Date]` $\rightarrow$ Expected value: **4,035 (100%)**
- Card 8: `[On-Time Departure Rate %]` $\rightarrow$ Formatted as percentage.

*Verification Gate*: If all cards return their exact expected values, the workspace data model and calculation engine are 100% verified.

