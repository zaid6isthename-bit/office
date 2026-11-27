# Known Limitations & Production Boundaries
## Group Export – Logistics Control Tower

1. **No Actual Vessel/Flight Departure (`ATD`)**: The verified source schema does not contain an established actual departure timestamp. Departure compliance (`ATD vs ETD`) is omitted until an external carrier feed or SharePoint ATD column is introduced.
2. **No Actual Arrival / Proof of Delivery (`ATA` / `POD`)**: The verified source schema contains `ETA` (estimated arrival) but no verified actual arrival or delivery timestamp. Physical delivery on-time % is omitted; `Consignment_Status` and `Performance` reflect source-reported classifications, and `[Pending Shipments Past ETA]` is strictly an operational schedule warning.
3. **No GPS / Route Telemetry**: No vehicle GPS coordinates, distance travelled, or route geometry exist.
4. **Unconfirmed Business SLAs & Fiscal Year**: `p_FiscalYearStartMonth` defaults to `1` (January) and hardcoded SLA dwell thresholds are omitted pending formal Finance and Logistics sign-off.
5. **Customer Code Verification Pending**: `Customer_Code` existence, completeness, and 1:1 stability against `Customer_Name` must be verified on the office laptop via `qry_CustomerCode_Validation`.
6. **11 Plant-Name Variations**: Raw `Plant_Code` values are preserved as the primary key; `Normalized_Plant_Group` is provisional pending Plant Operations sign-off.
7. **Power BI Service Refresh**: Requires separate OAuth2 credential binding in Power BI Service after publishing from Power BI Desktop.
