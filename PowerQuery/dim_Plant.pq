/*
    =============================================================================
    Table Query: dim_Plant (Production - Case-Safe PK)
    Description: Dimension extracting manufacturing and dispatch plant entities.
                 Deduplicates on uppercase Plant_Key so case-insensitive VertiPaq
                 never encounters duplicate primary key errors (e.g., "Plant-01"
                 vs "PLANT-01"). Preserves raw variations in Raw_Plant_Variations.
    Author: Principal Power BI Solution Architect & Senior M Engineer
    =============================================================================
*/

let
    Source = fct_ShipmentTracking,
    SelectedColumns = Table.SelectColumns(Source, {"Plant_Code", "Plant_Key"}),
    FilteredBlanks = Table.SelectRows(SelectedColumns, each [Plant_Key] <> null and [Plant_Key] <> "" and [Plant_Key] <> "UNASSIGNED_PLANT"),
    
    // Group by uppercase Plant_Key so VertiPaq (case-insensitive) has 100% unique PKs
    GroupedPlants = Table.Group(FilteredBlanks, {"Plant_Key"}, {
        {"Plant_Display_Name", each List.First([Plant_Code]), type text},
        {"Raw_Plant_Variations", each Text.Combine(List.Distinct([Plant_Code]), " | "), type text}
    }),
    
    // Controlled Provisional Normalization Mapping
    AddNormalizedGroup = Table.AddColumn(GroupedPlants, "Normalized_Plant_Group", each 
        if Text.Contains([Plant_Key], "PLANT-01") then "Plant-01 (Provisional Group)"
        else if Text.Contains([Plant_Key], "PLANT-02") then "Plant-02 (Provisional Group)"
        else if Text.Contains([Plant_Key], "PLANT-03") then "Plant-03 (Provisional Group)"
        else if Text.Contains([Plant_Key], "PLANT-04") then "Plant-04 (Provisional Group)"
        else if Text.Contains([Plant_Key], "CENTRAL") then "Central Hub (Provisional Group)"
        else [Plant_Display_Name], type text),
            
    AddMappingStatus = Table.AddColumn(AddNormalizedGroup, "Mapping_Status", each 
        if [Plant_Display_Name] = [Normalized_Plant_Group] then "Unmapped / Raw"
        else "Provisional Grouping (Awaiting Sign-Off)", type text),
    
    UnknownRow = #table(
        {"Plant_Key", "Plant_Display_Name", "Raw_Plant_Variations", "Normalized_Plant_Group", "Mapping_Status"},
        {{"UNASSIGNED_PLANT", "Unassigned Plant", "UNASSIGNED_PLANT", "Unassigned", "System Fallback"}}
    ),
    CombinedWithDefault = Table.Combine({AddMappingStatus, UnknownRow}),
    UniquePlants = Table.Distinct(CombinedWithDefault, {"Plant_Key"}),
    SortedRows = Table.Sort(UniquePlants, {{"Plant_Key", Order.Ascending}})
in
    SortedRows
