# Open Questions & Unresolved Requirements (Phase 2.1 Reconciled)
## Group Export – Logistics Control Tower

The following open questions and unresolved requirements require formal clarification from client business stakeholders and IT administrators before proceeding with production deployment.

---

### Category A: Data Availability & Milestone Tracking Requirements

1. **Actual Physical Departure Timestamps (`ATD`) (Critical Gap)**:
   - **Audited Reality**: The source tracking workbook contains `ETD` (estimated departure) and `Factory_Dispatch_Date` (plant exit), but **no verified actual vessel or aircraft departure timestamp (`ATD`)**.
   - **Question for Business / IT**: Will the company integrate an external ocean shipping line EDI or airline flight status API to capture actual departure dates? If not, departure compliance cannot be calculated.

2. **Actual Physical Arrival & Delivery Timestamps (`ATA`) (Critical Gap)**:
   - **Audited Reality**: The source tracking workbook contains `ETA` (estimated arrival), but **no verified actual arrival date (`ATA`) or confirmed delivery timestamp**.
   - **Question for Business / IT**: Will the company integrate an external container tracking feed or destination customs manifest to capture physical port arrival dates? If not, physical delivery on-time performance cannot be independently calculated.

3. **Customer Code Completeness & Cardinality vs. Customer Name**:
   - **Audited Reality**: Earlier workbook inspection identified a `Customer Code` field, but the 107-column source workbook is not in this workspace to verify its completeness, uniqueness, or 1:1 mapping to `Customer Name`.
   - **Question for Business / Data Owner**: Is `Customer Code` 100% populated across all 4,035 rows? Does one `Customer Code` map cleanly to one `Customer Name` (or unify spelling variants), or do multiple codes map to the same customer?

4. **Operational Meaning of `Performance` and `Consignment Status`**:
   - **Audited Reality**: The source dataset contains both `Consignment Status` (On Time: 3,698, Delayed: 276, Blank: 61) and `Performance` (Passed: 2,011, Pending: 1,284, Failed: 414, Blank: 326).
   - **Question for Business**: What is the exact operational distinction between `Consignment Status` and `Performance`? Does `Performance = Passed` signify delivery completion, customs clearance pass, or financial invoice closure?

---

### Category B: Service Level Agreements (SLAs) & Business Rules

4. **Approved Arrival Delay Tolerance (Grace Period)**:
   - **Question for Business**: What grace period (in elapsed calendar days past ETA) should be allowed before an active consignment is classified as "Overdue / At Risk"? Does this vary by modality (`Air` vs `Sea` vs `Courier` vs `Sea + Air`)?

5. **Internal Milestone Dwell Targets**:
   - **Question for Operations**: What are the approved SLA targets for:
     - Factory Dwell (`Packing Completed` $\rightarrow$ `Factory Dispatch`)?
     - Plant-to-Port Transit (`Factory Dispatch` $\rightarrow$ `Port Carting`)?
     - Customs Dwell (`Port Carting` $\rightarrow$ `Let Export Order [LEO]`)?
     - Documentation Release (`LEO` $\rightarrow$ `BL / AWB Issuance`)?

6. **Financial Year Calendar**:
   - **Question for Finance**: What is the official corporate fiscal year start month (e.g. Month 1 for January calendar year, Month 4 for April financial year)?

---

### Category C: Technical & SharePoint Infrastructure

7. **SharePoint Tenant Connectivity & Authentication**:
   - **Request for IT Administrator**: Please provide the exact SharePoint Online site collection URL hosting the `Group Export Shipment Tracking` list.
   - **Authentication Choice**: Confirm whether scheduled refreshes in Power BI Service will use an Azure AD App Registration (Service Principal) or an organizational account.

8. **SharePoint Internal Field Schema (`StaticName`)**:
   - **Request for IT**: Provide the PnP PowerShell export of list field metadata:
     ```powershell
     Get-PnPField -List "Group Export Shipment Tracking" | Select-Object Title, InternalName, TypeAsString | Export-Csv -Path "SharePoint_Field_Schema.csv" -NoTypeInformation
     ```

9. **SharePoint List View Threshold & Column Indexing**:
   - **Audited Reality**: The dataset contains 4,035 records and will soon cross the standard 5,000-item SharePoint list view threshold.
   - **Question for IT**: Have indexed columns been applied to `Shipment_ID`, `ETD`, `ETA`, `Plant`, `Consignment Status`, and `Performance` to prevent threshold throttling during scheduled cloud refreshes?
