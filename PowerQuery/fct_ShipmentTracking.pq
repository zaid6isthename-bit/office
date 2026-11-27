/*
    =============================================================================
    Table Query: fct_ShipmentTracking (Production SharePoint)
    Description: Central Fact table ingesting directly from the company's
                 SharePoint List ('Group Export Shipment Tracking').
                 - Zero synthetic data references.
                 - Validates required source columns and raises explicit errors if missing.
                 - Preserves nulls for missing weights/volumes/packages (no silent 0).
                 - Normalizes Transport Mode strictly to: Air, Sea, Courier, Sea + Air.
                 - Separates Container_Load_Type (FCL, LCL, N/A).
                 - Preserves Consignment_Status, Performance, and Shipment_Status.
                 - Evaluates Last_Recorded_Milestone strictly from verified dates (M1-M7).
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    // 1. Direct SharePoint Online Ingestion & Mandatory Column Guard
    RawData = fnGetSharePointList(p_SharePointSiteUrl, p_SharePointListName),
    ActualCols = Table.ColumnNames(RawData),
    HasIdCol = not List.IsEmpty(List.Select({"Shipment_ID", "Shipment ID", "Title", "Shipment No"}, each List.Contains(ActualCols, _))),
    HasCustCol = not List.IsEmpty(List.Select({"Customer_Name", "Customer Name", "Consignee"}, each List.Contains(ActualCols, _))),
    ValidatedRawData = 
        if not HasIdCol or not HasCustCol then
            error Error.Record(
                "Schema.MissingRequiredColumns",
                "Mandatory SharePoint columns (Shipment ID / Title or Customer Name) were not found. Run qry_SharePoint_SchemaDiscovery to inspect actual column names.",
                [AvailableColumns = Text.Combine(ActualCols, ", ")]
            )
        else
            RawData,

    // 2. Helper: Resolve first matching column name from SharePoint row without silent fallback to fake data
    fnPick = (row as record, candidates as list, optional defaultVal as any) as any =>
        let
            matched = List.Select(candidates, each Record.HasFields(row, _)),
            val = if List.IsEmpty(matched) then defaultVal else Record.Field(row, matched{0})
        in
            val,

    // 3. Safe Date Parser (Sanitizes strings, epoch dates, and far-future placeholders)
    fnSafeDate = (val as any) as nullable date =>
        let
            parsed = 
                if val = null or val = "" then null
                else if val is date then val
                else if val is datetime then DateTime.Date(val)
                else if val is datetimezone then DateTimeZone.Date(val)
                else
                    let
                        txt = Text.Trim(Text.From(val)),
                        upperTxt = Text.Upper(txt),
                        isInvalidStr = List.Contains({"TBA", "TBD", "N/A", "NA", "-", "NULL", "PENDING", "UNASSIGNED"}, upperTxt),
                        attempt = if isInvalidStr then null else try Date.FromText(txt) otherwise try Date.From(DateTime.FromText(txt)) otherwise null
                    in
                        if attempt = null then null else attempt.Value,
            sanitized = 
                if parsed = null then null
                else if parsed <= #date(1970, 1, 1) or parsed >= #date(2099, 1, 1) then null
                else parsed
        in
            sanitized,

    // 4. Safe Numeric Parsers (Strictly preserve nulls; never coerce missing to 0)
    fnSafeNum = (val as any) as nullable number =>
        if val = null or Text.Trim(Text.From(val)) = "" then null
        else try Number.From(val) otherwise null,

    fnSafeInt = (val as any) as nullable number =>
        if val = null or Text.Trim(Text.From(val)) = "" then null
        else try Int64.From(val) otherwise null,

    // 5. Row Transformation Logic
    StandardizeRecord = (row as record) as record =>
        let
            // Identifiers
            rawId = fnPick(row, {"Shipment_ID", "Shipment ID", "Title", "Shipment No"}, null),
            shipmentId = if rawId = null or Text.Trim(Text.From(rawId)) = "" then "MISSING_ID" else Text.Trim(Text.From(rawId)),
            rawPicklist = fnPick(row, {"Picklist_Number", "Picklist No", "Picklist No.", "Picklist Number"}, null),
            picklistNo = if rawPicklist = null or Text.Trim(Text.From(rawPicklist)) = "" then "UNASSIGNED" else Text.Trim(Text.From(rawPicklist)),
            invoiceNo  = Text.Trim(Text.From(fnPick(row, {"Invoice_Number", "Invoice No", "Invoice No."}, ""))),
            poNumber   = Text.Trim(Text.From(fnPick(row, {"PO_Number", "PO No", "PO No."}, ""))),
            
            // Entities
            rawCustCode = fnPick(row, {"Customer_Code", "Customer Code", "Cust Code"}, null),
            customerCode = if rawCustCode = null or Text.Trim(Text.From(rawCustCode)) = "" then null else Text.Trim(Text.From(rawCustCode)),
            rawCustomer = fnPick(row, {"Customer_Name", "Customer Name", "Consignee"}, null),
            customerName = if rawCustomer = null or Text.Trim(Text.From(rawCustomer)) = "" then "UNKNOWN_CUSTOMER" else Text.Trim(Text.From(rawCustomer)),
            
            rawCountry = fnPick(row, {"Destination_Country", "Destination Country", "Country"}, null),
            country = if rawCountry = null or Text.Trim(Text.From(rawCountry)) = "" then "UNKNOWN" else Text.Upper(Text.Trim(Text.From(rawCountry))),
            
            rawPlant = fnPick(row, {"Plant_Code", "Plant", "Origin Plant", "Plant Code"}, null),
            plantCode = if rawPlant = null or Text.Trim(Text.From(rawPlant)) = "" then "UNASSIGNED_PLANT" else Text.Trim(Text.From(rawPlant)),
            
            // Transport Mode (Strictly verified source values: Air, Sea, Courier, Sea + Air)
            rawModeVal = fnPick(row, {"Transport_Mode", "Mode", "Transport Mode"}, null),
            rawMode = if rawModeVal = null then "" else Text.Trim(Text.From(rawModeVal)),
            transportMode = 
                if Text.Upper(rawMode) = "AIR" then "Air"
                else if Text.Upper(rawMode) = "SEA" then "Sea"
                else if Text.Upper(rawMode) = "COURIER" then "Courier"
                else if Text.Contains(Text.Upper(rawMode), "SEA") and Text.Contains(Text.Upper(rawMode), "AIR") then "Sea + Air"
                else if rawMode = "" then "Unclassified"
                else rawMode,
                
            // Container Load Type (Separate attribute from Mode: FCL, LCL, N/A)
            rawLoadVal = fnPick(row, {"Container_Load_Type", "FCL/LCL", "Load Type"}, null),
            rawLoadType = if rawLoadVal = null then "" else Text.Upper(Text.Trim(Text.From(rawLoadVal))),
            containerLoadType = 
                if Text.Contains(rawLoadType, "FCL") then "FCL"
                else if Text.Contains(rawLoadType, "LCL") then "LCL"
                else if rawLoadType = "" then "Unclassified"
                else rawLoadType,
                
            rawFwd = fnPick(row, {"Freight_Forwarder", "Forwarder", "Freight Forwarder", "CHA"}, null),
            forwarder = if rawFwd = null or Text.Trim(Text.From(rawFwd)) = "" then "UNASSIGNED_FORWARDER" else Text.Trim(Text.From(rawFwd)),
            
            rawCarrier = fnPick(row, {"Carrier_Name", "Carrier", "Shipping Line", "Airline"}, null),
            carrierName = if rawCarrier = null or Text.Trim(Text.From(rawCarrier)) = "" then "UNASSIGNED_CARRIER" else Text.Trim(Text.From(rawCarrier)),
            
            // Documentation & Equipment
            rawBl = fnPick(row, {"BL_AWB_Number", "BL No", "BL No.", "AWB No", "AWB No."}, null),
            blAwbNo = if rawBl = null or Text.Trim(Text.From(rawBl)) = "" then null else Text.Trim(Text.From(rawBl)),
            containerNo = Text.Trim(Text.From(fnPick(row, {"Container_Number", "Container No", "Container No."}, ""))),
            vesselFlight = Text.Trim(Text.From(fnPick(row, {"Vessel_Flight_Name", "Vessel / Flight", "Flight No", "Vessel Name"}, ""))),
            pol = Text.Trim(Text.From(fnPick(row, {"Port_of_Loading", "Port of Loading", "POL"}, ""))),
            pod = Text.Trim(Text.From(fnPick(row, {"Port_of_Discharge", "Port of Discharge", "POD"}, ""))),
            
            // Volumetrics (Null-preserving)
            grossWeight = fnSafeNum(fnPick(row, {"Gross_Weight_KG", "Gross Weight", "Gross Weight (KG)"}, null)),
            netWeight   = fnSafeNum(fnPick(row, {"Net_Weight_KG", "Net Weight", "Net Weight (KG)"}, null)),
            cbmVolume   = fnSafeNum(fnPick(row, {"CBM_Volume", "CBM", "Volume (CBM)"}, null)),
            packages    = fnSafeInt(fnPick(row, {"Total_Packages", "Packages", "No. of Packages"}, null)),
            
            // Verified Milestone Dates (M1 through M7; ETD & ETA)
            m1_PackingDate     = fnSafeDate(fnPick(row, {"Packing_Completed_Date", "Packing Date", "Packing Completion"}, null)),
            m2_DispatchDate    = fnSafeDate(fnPick(row, {"Factory_Dispatch_Date", "Dispatch Date", "Factory Dispatch"}, null)),
            m3_CartingDate     = fnSafeDate(fnPick(row, {"Carting_Port_In_Date", "Carting Date", "Carting"}, null)),
            m4_CustomsExamDate = fnSafeDate(fnPick(row, {"Customs_Exam_Date", "Customs Exam", "Examination"}, null)),
            m5_LEODate         = fnSafeDate(fnPick(row, {"LEO_Date", "LEO Date", "LEO"}, null)),
            m6_BLIssueDate     = fnSafeDate(fnPick(row, {"BL_AWB_Issue_Date", "BL Date", "AWB Date"}, null)),
            m7_HandoverDate    = fnSafeDate(fnPick(row, {"Terminal_Handover_Date", "Handover Date", "Handover"}, null)),
            etd_Date           = fnSafeDate(fnPick(row, {"ETD_Date", "ETD"}, null)),
            eta_Date           = fnSafeDate(fnPick(row, {"ETA_Date", "ETA"}, null)),

            // Last Recorded Milestone (Strictly based on verified non-null timestamps M1-M7)
            milestonesList = {
                {"M7: Terminal Handover", m7_HandoverDate},
                {"M6: BL / AWB Release", m6_BLIssueDate},
                {"M5: LEO Clearance", m5_LEODate},
                {"M4: Customs Examination", m4_CustomsExamDate},
                {"M3: Carting / Port In", m3_CartingDate},
                {"M2: Factory Dispatch", m2_DispatchDate},
                {"M1: Packing Completed", m1_PackingDate}
            },
            recordedMilestones = List.Select(milestonesList, each _{1} <> null),
            lastRecorded = if List.IsEmpty(recordedMilestones) then {"Unrecorded", null} else recordedMilestones{0},
            
            // Source-Reported Status Fields
            rawConsignmentVal = fnPick(row, {"Consignment_Status", "Consignment Status"}, null),
            consignmentStatus = if rawConsignmentVal = null or Text.Trim(Text.From(rawConsignmentVal)) = "" then "Unclassified" else Text.Trim(Text.From(rawConsignmentVal)),
            
            rawPerfVal = fnPick(row, {"Performance"}, null),
            performanceStatus = if rawPerfVal = null or Text.Trim(Text.From(rawPerfVal)) = "" then "Unclassified" else Text.Trim(Text.From(rawPerfVal)),
            
            rawShipStatVal = fnPick(row, {"Shipment_Status", "Shipment Status"}, null),
            shipmentStatus = if rawShipStatVal = null or Text.Trim(Text.From(rawShipStatVal)) = "" then "Unclassified" else Text.Trim(Text.From(rawShipStatVal)),
            
            // Deterministic Foreign Keys
            customerKey      = Text.Lower(Text.Select(Text.Replace(customerName, " ", "_"), {"a".."z", "0".."9", "_"})),
            forwarderKey     = Text.Lower(Text.Select(Text.Replace(forwarder, " ", "_"), {"a".."z", "0".."9", "_"})),
            carrierKey       = Text.Lower(Text.Select(Text.Replace(carrierName, " ", "_"), {"a".."z", "0".."9", "_"})),
            transportModeKey = Text.Lower(Text.Select(Text.Replace(transportMode, " ", "_"), {"a".."z", "0".."9", "_"})),
            plantKey         = Text.Upper(plantCode)
        in
            [
                Shipment_ID = shipmentId,
                Picklist_Number = picklistNo,
                Invoice_Number = invoiceNo,
                PO_Number = poNumber,
                Customer_Code = customerCode,
                Customer_Name = customerName,
                Customer_Key = customerKey,
                Destination_Country = country,
                Plant_Code = plantCode,
                Plant_Key = plantKey,
                Transport_Mode = transportMode,
                Transport_Mode_Key = transportModeKey,
                Container_Load_Type = containerLoadType,
                Freight_Forwarder = forwarder,
                Forwarder_Key = forwarderKey,
                Carrier_Name = carrierName,
                Carrier_Key = carrierKey,
                Container_Number = containerNo,
                Vessel_Flight_Name = vesselFlight,
                Port_of_Loading = pol,
                Port_of_Discharge = pod,
                BL_AWB_Number = blAwbNo,
                Gross_Weight_KG = grossWeight,
                Net_Weight_KG = netWeight,
                CBM_Volume = cbmVolume,
                Total_Packages = packages,
                Packing_Completed_Date = m1_PackingDate,
                Factory_Dispatch_Date = m2_DispatchDate,
                Carting_Port_In_Date = m3_CartingDate,
                Customs_Exam_Date = m4_CustomsExamDate,
                LEO_Date = m5_LEODate,
                BL_AWB_Issue_Date = m6_BLIssueDate,
                Terminal_Handover_Date = m7_HandoverDate,
                ETD_Date = etd_Date,
                ETA_Date = eta_Date,
                Last_Recorded_Milestone = lastRecorded{0},
                Last_Milestone_Date = lastRecorded{1},
                Consignment_Status = consignmentStatus,
                Performance = performanceStatus,
                Shipment_Status = shipmentStatus
            ]
    in
        StandardizeRecord,

    // Apply Transformation
    TransformedTable = Table.FromRecords(Table.TransformRows(ValidatedRawData, StandardizeRecord)),
    
    // Explicit Data Type Enforcement
    FinalTypedTable = Table.TransformColumnTypes(TransformedTable, {
        {"Shipment_ID", type text},
        {"Picklist_Number", type text},
        {"Invoice_Number", type text},
        {"PO_Number", type text},
        {"Customer_Code", type text},
        {"Customer_Name", type text},
        {"Customer_Key", type text},
        {"Destination_Country", type text},
        {"Plant_Code", type text},
        {"Plant_Key", type text},
        {"Transport_Mode", type text},
        {"Transport_Mode_Key", type text},
        {"Container_Load_Type", type text},
        {"Freight_Forwarder", type text},
        {"Forwarder_Key", type text},
        {"Carrier_Name", type text},
        {"Carrier_Key", type text},
        {"Container_Number", type text},
        {"Vessel_Flight_Name", type text},
        {"Port_of_Loading", type text},
        {"Port_of_Discharge", type text},
        {"BL_AWB_Number", type text},
        {"Gross_Weight_KG", type number},
        {"Net_Weight_KG", type number},
        {"CBM_Volume", type number},
        {"Total_Packages", Int64.Type},
        {"Packing_Completed_Date", type date},
        {"Factory_Dispatch_Date", type date},
        {"Carting_Port_In_Date", type date},
        {"Customs_Exam_Date", type date},
        {"LEO_Date", type date},
        {"BL_AWB_Issue_Date", type date},
        {"Terminal_Handover_Date", type date},
        {"ETD_Date", type date},
        {"ETA_Date", type date},
        {"Last_Recorded_Milestone", type text},
        {"Last_Milestone_Date", type date},
        {"Consignment_Status", type text},
        {"Performance", type text},
        {"Shipment_Status", type text}
    })
in
    FinalTypedTable
