/*
    =============================================================================
    Query: qry_CustomerCode_Validation (Production Diagnostic)
    Description: Audits the actual SharePoint list for a Customer Code column,
                 evaluating completeness, uniqueness, and 1:1 vs 1:Many mapping
                 against Customer Name before deciding natural key promotion.
    Author: Principal Power BI Solution Architect & Data Quality Auditor
    =============================================================================
*/

let
    RawList = fnGetSharePointList(p_SharePointSiteUrl, p_SharePointListName),
    ColNames = Table.ColumnNames(RawList),
    
    // Detect candidate Customer Code and Customer Name columns
    CodeCandidates = List.Select({"Customer Code", "Customer_Code", "Cust Code", "CustomerCode"}, each List.Contains(ColNames, _)),
    NameCandidates = List.Select({"Customer Name", "Customer_Name", "Consignee"}, each List.Contains(ColNames, _)),
    
    CodeCol = if List.IsEmpty(CodeCandidates) then null else CodeCandidates{0},
    NameCol = if List.IsEmpty(NameCandidates) then null else NameCandidates{0},
    
    TotalRows = Table.RowCount(RawList),
    
    SummaryTable = 
        if TotalRows = 0 then
            #table(
                {"Metric", "Value", "Assessment"},
                {{"Total Source Rows", "0", "SharePoint list is empty."}}
            )
        else if CodeCol = null then
            #table(
                {"Metric", "Value", "Assessment"},
                {
                    {"Customer Code Column Found", "NO", "Customer Code does not exist under expected names. Retain Customer_Key fallback."},
                    {"Total Source Rows", Text.From(TotalRows), "Baseline row count"}
                }
            )
        else if NameCol = null then
            #table(
                {"Metric", "Value", "Assessment"},
                {
                    {"Customer Code Column Found", CodeCol, "Verified present in SharePoint"},
                    {"Customer Name Column Found", "NO", "Cannot evaluate 1:1 mapping because Customer Name column was not found."}
                }
            )
        else
            let
                Selected = Table.SelectColumns(RawList, {CodeCol, NameCol}),
                Renamed = Table.RenameColumns(Selected, {{CodeCol, "Code"}, {NameCol, "Name"}}),
                Cleaned = Table.TransformColumns(Renamed, {
                    {"Code", each if _ = null then null else Text.Trim(Text.From(_)), type text},
                    {"Name", each if _ = null then null else Text.Trim(Text.From(_)), type text}
                }),
                NonBlankCodes = Table.SelectRows(Cleaned, each [Code] <> null and [Code] <> ""),
                CompletenessPct = Number.Round(Table.RowCount(NonBlankCodes) / TotalRows * 100, 2),
                DistinctPairs = Table.Distinct(NonBlankCodes),
                DistinctCodes = Table.RowCount(Table.Distinct(NonBlankCodes, {"Code"})),
                DistinctNames = Table.RowCount(Table.Distinct(NonBlankCodes, {"Name"})),
                IsOneToOne = Table.RowCount(DistinctPairs) = DistinctCodes and DistinctCodes = DistinctNames
            in
                #table(
                    {"Metric", "Value", "Assessment"},
                    {
                        {"Customer Code Column Found", CodeCol, "Verified present in SharePoint"},
                        {"Total Source Rows", Text.From(TotalRows), "Baseline row count"},
                        {"Non-Blank Code Rows", Text.From(Table.RowCount(NonBlankCodes)) & " (" & Text.From(CompletenessPct) & "%)", if CompletenessPct = 100 then "100% Complete" else "Incomplete - contains nulls"},
                        {"Distinct Customer Codes", Text.From(DistinctCodes), "Unique code count"},
                        {"Distinct Customer Names", Text.From(DistinctNames), "Unique name count"},
                        {"Distinct Code-Name Pairs", Text.From(Table.RowCount(DistinctPairs)), if IsOneToOne then "Clean 1:1 Mapping" else "1:Many or Many:1 exists - inspect pairs"}
                    }
                )
in
    SummaryTable
