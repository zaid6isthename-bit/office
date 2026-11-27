# Production Validation Checklist (Office Laptop & Live SharePoint)
## Group Export – Logistics Control Tower

All checks below must be **empirically executed** on the authorized office laptop against the live SharePoint List (`Group Export Shipment Tracking`). Do not mark any item `[x]` until actually observed passing.

---

### A. Connectivity & Schema Validation
- [ ] **1. SharePoint Connection Succeeds**: Organizational M365 OAuth 2.0 sign-in succeeds on `p_SharePointSiteUrl` with zero credential errors.
- [ ] **2. Correct List Selected**: `Group Export Shipment Tracking` is located and loaded without `SharePoint.ListNotFound`.
- [ ] **3. Schema Discovery Passes**: `qry_SharePoint_SchemaDiscovery` shows `MATCHED` for all mandatory fields (`Shipment_ID`, `Picklist_Number`, `Customer_Name`, `Plant_Code`, `Transport_Mode`, `ETD_Date`, `ETA_Date`, `Consignment_Status`, `Performance`).
- [ ] **4. Customer Code Audit Reviewed**: `qry_CustomerCode_Validation` executed; decision documented on whether `Customer_Code` is complete/1:1 or `Customer_Key` fallback is retained.

### B. Data Completeness & Integrity
- [ ] **5. Full Record Retrieval (Pagination Check)**: `COUNTROWS(fct_ShipmentTracking)` in Power BI exactly matches total item count in SharePoint **List Settings** (no silent truncation at 100 / 500 / 5,000 items).
- [ ] **6. Zero Synthetic Data**: Confirmed `SampleData/` is never referenced; all rows originate from SharePoint.
- [ ] **7. Duplicate Shipment IDs Checked**: `DISTINCTCOUNT(fct_ShipmentTracking[Shipment_ID])` equals `[Total Shipments]` (or duplicate IDs are logged and resolved).
- [ ] **8. Dimension Keys Unique**: `dim_Customer[Customer_Key]`, `dim_Plant[Plant_Code]`, `dim_Forwarder[Forwarder_Key]`, `dim_Carrier[Carrier_Key]`, `dim_TransportMode[Transport_Mode_Key]`, and `dim_Date[Date]` each have 100% unique keys.

### C. Semantic Model & DAX Validation
- [ ] **9. All 7 Relationships Active/Configured**: 6 active `1:*` single-direction relationships + 1 inactive date relationship (`Factory_Dispatch_Date`) verified with zero Many-to-Many warnings.
- [ ] **10. Source Reconciliation Matches**:
  - `[Source Consignment On-Time]`, `[Source Consignment Delayed]`, `[Source Consignment Unclassified]` sum to `[Total Shipments]`.
  - `[Performance Passed]`, `[Performance Pending]`, `[Performance Failed]`, `[Performance Unclassified]` sum to `[Total Shipments]`.
- [ ] **11. Null Preservation Verified**: `[Missing Gross Weight Count]` accurately counts blank weights (not coerced to `0`), and `[Average Weight per Shipment (MT)]` excludes nulls from its denominator.

### D. Report Interactivity & Repeatability
- [ ] **12. Date Filtering Works**: Slicing by `dim_Date[Year_Month]` filters ETD-based visuals, and `[Dispatched Shipments (By Dispatch Date)]` reflects `Factory_Dispatch_Date`.
- [ ] **13. Entity & Mode Slicers Work**: Customer, Plant, Forwarder, Carrier, and Transport Mode slicers cross-filter all 4 pages accurately.
- [ ] **14. Shipment Monitoring Register**: Page 2 table displays real SharePoint shipment rows, search/filters work, and drill-through functions.
- [ ] **15. Export Milestones & Performance Pages**: Pages 3 and 4 render real milestone counts (M1–M7) and performance breakdowns without errors.
- [ ] **16. Repeatable Refresh**: Clicking **Refresh** a second time completes cleanly without schema or key errors.
