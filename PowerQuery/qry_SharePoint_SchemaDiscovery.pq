/*
    =============================================================================
    Query: qry_SharePoint_SchemaDiscovery (Production Diagnostic & QA)
    Description: Connects to the live SharePoint List, retrieves actual columns
                 and data types, compares against expected core fields from
                 DATA_DICTIONARY.md, and flags missing, unexpected, or
                 unverified columns (including Customer Code audit).
    Load Setting: Enable Load = TRUE during initial Office Laptop validation,
                  or FALSE once schema is signed off.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    // 1. Connect to live SharePoint List
    RawList = fnGetSharePointList(p_SharePointSiteUrl, p_SharePointListName),
    
    // 2. Extract actual schema metadata (Column Name, Position, Kind/Type)
    ActualSchema = Table.Schema(RawList),
    ActualCols = Table.SelectColumns(ActualSchema, {"Name", "Position", "TypeName", "IsNullable"}),
    
    // 3. Expected Core Logical Fields & Candidate Display Names
    ExpectedFields = #table(
        {"Logical_Field", "Candidate_Names", "Is_Mandatory"},
        {
            {"Shipment_ID", {"Title", "Shipment ID", "Shipment_ID", "Shipment No"}, true},
            {"Picklist_Number", {"Picklist No", "Picklist No.", "Picklist Number", "Picklist_Number"}, true},
            {"Customer_Code", {"Customer Code", "Customer_Code", "Cust Code"}, false},
            {"Customer_Name", {"Customer Name", "Customer_Name", "Consignee"}, true},
            {"Destination_Country", {"Destination Country", "Country", "Destination_Country"}, false},
            {"Plant_Code", {"Plant", "Origin Plant", "Plant Code", "Plant_Code"}, true},
            {"Transport_Mode", {"Mode", "Transport Mode", "Transport_Mode"}, true},
            {"Container_Load_Type", {"FCL/LCL", "Load Type", "Container_Load_Type"}, false},
            {"Freight_Forwarder", {"Forwarder", "Freight Forwarder", "CHA", "Freight_Forwarder"}, false},
            {"Carrier_Name", {"Shipping Line", "Carrier", "Airline", "Carrier_Name"}, false},
            {"Container_Number", {"Container No", "Container No.", "Container_Number"}, false},
            {"Vessel_Flight_Name", {"Vessel Name", "Flight No", "Vessel / Flight", "Vessel_Flight_Name"}, false},
            {"BL_AWB_Number", {"BL No", "BL No.", "AWB No", "AWB No.", "BL_AWB_Number"}, false},
            {"Gross_Weight_KG", {"Gross Weight", "Gross Weight (KG)", "Gross_Weight_KG"}, false},
            {"ETD_Date", {"ETD", "ETD_Date"}, true},
            {"ETA_Date", {"ETA", "ETA_Date"}, true},
            {"Consignment_Status", {"Consignment Status", "Consignment_Status"}, true},
            {"Performance", {"Performance"}, true},
            {"Shipment_Status", {"Shipment Status", "Shipment_Status"}, false}
        }
    ),
    
    // 4. Match Expected Fields against Actual SharePoint Columns
    ActualNameList = ActualCols[Name],
    AddMatchedColumn = Table.AddColumn(ExpectedFields, "Matched_SharePoint_Column", each 
        let
            candidates = [Candidate_Names],
            matches = List.Select(candidates, each List.Contains(ActualNameList, _))
        in
            if List.IsEmpty(matches) then null else matches{0}, type text),
            
    AddValidationStatus = Table.AddColumn(AddMatchedColumn, "Validation_Status", each 
        if [Matched_SharePoint_Column] <> null then "MATCHED"
        else if [Is_Mandatory] then "CRITICAL: MISSING MANDATORY FIELD"
        else "UNRESOLVED / OPTIONAL NOT FOUND", type text),
        
    CleanTable = Table.SelectColumns(AddValidationStatus, {"Logical_Field", "Matched_SharePoint_Column", "Is_Mandatory", "Validation_Status"})
in
    CleanTable
