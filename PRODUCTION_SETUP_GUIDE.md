# Production Setup, Authentication & Refresh Guide
## Group Export – Logistics Control Tower

---

## 1. Office Laptop Configuration & Authentication

1. **Prerequisites**:
   - Microsoft Power BI Desktop (November 2024 or later) installed on the authorized corporate laptop.
   - Organizational Microsoft 365 account with at least **Read** permission on the SharePoint List `Group Export Shipment Tracking`.
2. **Create PBIP Scaffold**:
   - Enable PBIP, TMDL, and PBIR in **File > Options and settings > Options > Preview features**.
   - Save a blank report as `GroupExport_ControlTower.pbip`.
3. **Configure Production Parameters (Power Query > Manage Parameters)**:
   - `p_SharePointSiteUrl` (Text): Enter the exact corporate SharePoint site collection URL (e.g., `https://<company>.sharepoint.com/sites/<SiteName>`).
   - `p_SharePointListName` (Text): `Group Export Shipment Tracking`
   - `p_FiscalYearStartMonth` (Decimal Number): `1` (or corporate finance-confirmed start month).
4. **Import Production Queries (`PowerQuery/`)**:
   - Load in exact order:
     1. `fnGetSharePointList` (Function — no load)
     2. `qry_SharePoint_SchemaDiscovery` (Enable Load = TRUE for initial audit)
     3. `qry_CustomerCode_Validation` (Enable Load = TRUE for initial audit)
     4. `fct_ShipmentTracking` (Enable Load = TRUE)
     5. `dim_Date` (Enable Load = TRUE)
     6. `dim_Customer` (Enable Load = TRUE)
     7. `dim_Plant` (Enable Load = TRUE)
     8. `dim_Forwarder` (Enable Load = TRUE)
     9. `dim_Carrier` (Enable Load = TRUE)
     10. `dim_TransportMode` (Enable Load = TRUE)
     11. `dim_MilestoneStatus` (Enable Load = TRUE)
5. **Authenticate via Organizational M365 Account**:
   - When prompted by Power BI Desktop, select **Organizational account** $\rightarrow$ **Sign in** with corporate Microsoft 365 credentials $\rightarrow$ Set privacy level to **Organizational**.
   - Never embed passwords, tokens, or secrets in M code.

---

## 2. SharePoint Pagination, List Threshold & Refresh Performance

- **Connector**: `SharePoint.Tables(siteUrl, [Implementation = "2.0", ApiVersion = 15])`.
- **List View Threshold (~5,000 items)**:
  - The baseline snapshot has ~4,035 records and is approaching SharePoint's 5,000-item list view threshold.
  - **Mandatory Office Check**: After running the first refresh, compare `COUNTROWS(fct_ShipmentTracking)` in Power BI against the total item count shown in SharePoint **List Settings** to confirm complete pagination retrieval (not truncated to 100, 500, or 5,000 rows).
- **Query Folding**:
  - `Implementation = "2.0"` supports limited OData folding, but row-by-row M transformations (`Table.TransformRows`) execute locally in the Mashup Engine after list retrieval. For ~4,000–20,000 rows this is fast; if the list grows significantly, index SharePoint columns (`Title`, `ETD`, `ETA`, `Modified`) and consider incremental refresh only after validating a reliable `Modified` DateTime column.
- **Power BI Service Scheduled Refresh (Additional Requirements)**:
  - Publishing to Power BI Service does **not** automatically configure cloud refresh.
  - In **Semantic Model Settings > Data source credentials**, re-authenticate using **OAuth2** (Organizational) with the SharePoint site URL. No On-Premises Data Gateway is required for SharePoint Online cloud-to-cloud refresh.

---

## 3. Error Troubleshooting Guide

| Error Message / Symptom | Root Cause | Resolution |
| :--- | :--- | :--- |
| `Configuration.InvalidSharePointUrl` | `p_SharePointSiteUrl` is blank or still has a placeholder URL. | Update `p_SharePointSiteUrl` to the real corporate SharePoint site URL. |
| `SharePoint.ListNotFound` | `p_SharePointListName` does not match the exact list title at that site. | Inspect the `Available lists` list in the error details and update `p_SharePointListName`. |
| `Access to the resource is forbidden` (403) | M365 account lacks Read permission on the SharePoint site/list, or cached wrong credential. | Clear permissions in **File > Options > Data source settings** and re-sign in with Organizational Account. |
| `CRITICAL: MISSING MANDATORY FIELD` in `qry_SharePoint_SchemaDiscovery` | Actual SharePoint column display/internal name differs from expected candidates in `fct_ShipmentTracking.pq`. | Inspect `Table.ColumnNames` in `qry_SharePoint_SchemaDiscovery` and add the exact SharePoint column name to the `fnPick` candidate list in `fct_ShipmentTracking.pq`. |
| Partial row count loaded (< SharePoint List Settings count) | SharePoint pagination or view throttling encountered. | Verify SharePoint list indexes and test `SharePoint.Tables` retrieval count against List Settings. |
