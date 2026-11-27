# Phase 3 — Semantic Model & Relationship Configuration
## Group Export – Logistics Control Tower

---

## 1. Model Relationships Matrix

In Power BI Desktop **Model View**, configure the following **7 relationships** (delete any auto-detected relationships that do not match this matrix):

| From Table & Column (1-Side) | To Table & Column (*-Side) | Cardinality | Status | Cross-Filter Direction | Business Justification |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `dim_Date[Date]` | `fct_ShipmentTracking[ETD_Date]` | `1 : *` | **Active** | Single (`dim_Date` $\rightarrow$ Fact) | Primary calendar axis for scheduled export departure volume and time-series trends. |
| `dim_Date[Date]` | `fct_ShipmentTracking[Factory_Dispatch_Date]` | `1 : *` | **Inactive** | Single (`dim_Date` $\rightarrow$ Fact) | Role-playing date link activated via `USERELATIONSHIP` in `[Dispatched Shipments (By Dispatch Date)]`. |
| `dim_Customer[Customer_Key]` | `fct_ShipmentTracking[Customer_Key]` | `1 : *` | **Active** | Single (`dim_Customer` $\rightarrow$ Fact) | Slices shipments by customer entity without Many-to-Many cardinality issues. |
| `dim_Plant[Plant_Key]` | `fct_ShipmentTracking[Plant_Key]` | `1 : *` | **Active** | Single (`dim_Plant` $\rightarrow$ Fact) | Slices shipments by case-safe `Plant_Key` while preserving raw plant variations and provisional plant group. |
| `dim_Forwarder[Forwarder_Key]` | `fct_ShipmentTracking[Forwarder_Key]` | `1 : *` | **Active** | Single (`dim_Forwarder` $\rightarrow$ Fact) | Independent slicing by Freight Forwarder / CHA. |
| `dim_Carrier[Carrier_Key]` | `fct_ShipmentTracking[Carrier_Key]` | `1 : *` | **Active** | Single (`dim_Carrier` $\rightarrow$ Fact) | Independent slicing by shipping line, airline, or express courier. |
| `dim_TransportMode[Transport_Mode_Key]` | `fct_ShipmentTracking[Transport_Mode_Key]` | `1 : *` | **Active** | Single (`dim_TransportMode` $\rightarrow$ Fact) | Independent slicing by verified Transport Mode (`Air`, `Sea`, `Courier`, `Sea + Air`). |

> [!NOTE]
> `dim_MilestoneStatus` is a disconnected reference/metadata table documenting the provisional 9-stage framework and mode-specific applicability flags (`Applies_Sea`, `Applies_Air`, `Applies_Courier`, `Applies_Sea_Air`).

---

## 2. Date Table & Sorting Configuration

1. **Mark as Date Table**: Right-click `dim_Date` $\rightarrow$ **Mark as date table** $\rightarrow$ Select `Date`.
2. **Sort-By Columns**:
   - `dim_Date[Month_Short]` $\rightarrow$ Sort by `dim_Date[Month_Number]`
   - `dim_Date[Month_Name]` $\rightarrow$ Sort by `dim_Date[Month_Number]`
   - `dim_Date[Quarter]` $\rightarrow$ Sort by `dim_Date[Quarter_Number]`
   - `dim_Date[Day_of_Week_Name]` $\rightarrow$ Sort by `dim_Date[Day_of_Week_Number]`
3. **Hide Technical Keys**: In Model View, set `Is Hidden = True` for:
   - `fct_ShipmentTracking[Customer_Key]`, `Partner_Key`, `Plant_Key`, `Date_Key_ETD`, `Date_Key_ETA`
   - `dim_Customer[Customer_Key]`
   - `dim_Plant[Plant_Key]`
   - `dim_CarrierForwarder[Partner_Key]`

---

## 3. Required Data Types Verification

Verify in **Table View** / **Model View** that all numeric and date columns match:
- **Dates**: `ETD_Date`, `ETA_Date`, `Packing_Completed_Date`, `Factory_Dispatch_Date`, `Carting_Port_In_Date`, `Customs_Exam_Date`, `LEO_Date`, `BL_AWB_Issue_Date`, `Terminal_Handover_Date`, `Last_Milestone_Date` $\rightarrow$ `Date`
- **Decimals**: `Gross_Weight_KG`, `Net_Weight_KG`, `CBM_Volume` $\rightarrow$ `Decimal Number` (must preserve `null` for missing values)
- **Whole Numbers**: `Total_Packages`, `Date_Key_ETD`, `Date_Key_ETA` $\rightarrow$ `Whole Number`

---

## 4. DAX Measure Import Order

1. Click **Enter Data** on the Home ribbon, create a blank table named `_Measures`, and click **Load**.
2. Create measures in `_Measures` in the following order:
   1. [`DAX/01_BaseMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/01_BaseMeasures.dax) (Base volume must exist first as downstream measures reference `[Total Shipments]`).
   2. [`DAX/02_MilestoneMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/02_MilestoneMeasures.dax) (References `[Total Shipments]`).
   3. [`DAX/03_PerformanceMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/03_PerformanceMeasures.dax) (Schedule monitoring warnings).
   4. [`DAX/04_DataQualityMeasures.dax`](file:///c:/Users/Zaid Mohammed/Downloads/GroupExport_ControlTower/DAX/04_DataQualityMeasures.dax) (Completeness & gap audits).
3. Delete `Column1` from `_Measures` to convert it into a pure Measure Table.
